#!/usr/bin/env bash
# Ejecuta las pruebas existentes de un requerimiento y guarda sus evidencias.
# No crea ni modifica pruebas, no reporta bugs y no cambia estados.

set -uo pipefail

uso() {
  cat <<'FIN'
Uso: app/test/run-tests.sh <requerimiento> [opciones]

  <requerimiento>     Carpeta o prefijo: rf_01, RF-01, rf_01_registro_y_...
  --solo <fases>      Fases separadas por coma: api,funcionales,carga (por defecto, todas)
  --carga <escenario> smoke (por defecto, 30 s) o load (50 usuarios)
  -y, --si            No pide confirmación antes de borrar datos
  -h, --help          Muestra esta ayuda

Las evidencias quedan en evidencias/<requerimiento>/<AAAA-MM-DD_HHMMSS>/
Sale con código 0 solo si todas las fases pedidas se ejecutaron y pasaron.
FIN
}

fallo() { echo "Error: $*" >&2; exit 2; }

TEST_DIR="$(cd "$(dirname "$0")" && pwd)"
APP_DIR="$(dirname "$TEST_DIR")"
RAIZ="$(dirname "$APP_DIR")"

REQ="" FASES="api,funcionales,carga" ESCENARIO="smoke" CONFIRMADO=0

while [ $# -gt 0 ]; do
  case "$1" in
    --solo) [ $# -ge 2 ] || fallo "falta el valor de --solo"; FASES="$2"; shift 2 ;;
    --carga) [ $# -ge 2 ] || fallo "falta el valor de --carga"; ESCENARIO="$2"; shift 2 ;;
    -y|--si) CONFIRMADO=1; shift ;;
    -h|--help) uso; exit 0 ;;
    -*) fallo "opción desconocida: $1" ;;
    *) [ -z "$REQ" ] || fallo "indica un solo requerimiento"; REQ="$1"; shift ;;
  esac
done

[ -n "$REQ" ] || { uso; exit 2; }
case "$ESCENARIO" in smoke|load) ;; *) fallo "--carga debe ser smoke o load" ;; esac
for fase in ${FASES//,/ }; do
  case "$fase" in api|funcionales|carga) ;; *) fallo "fase desconocida: $fase" ;; esac
done

# RF-01 -> rf_01; se busca la única carpeta de casos que empiece así.
prefijo="$(echo "$REQ" | tr 'A-Z-' 'a-z_')"
coincidencias=()
for dir in "$RAIZ/casos_de_prueba/$prefijo" "$RAIZ/casos_de_prueba/${prefijo}_"*; do
  [ -d "$dir" ] && coincidencias+=("$(basename "$dir")")
done
[ ${#coincidencias[@]} -eq 1 ] || fallo "'$REQ' coincide con ${#coincidencias[@]} requerimientos en casos_de_prueba/"
REQ="${coincidencias[0]}"

pide() { case ",$FASES," in *",$1,"*) return 0 ;; *) return 1 ;; esac; }

if { pide api || pide funcionales; } && [ "$CONFIRMADO" -eq 0 ]; then
  [ -t 0 ] || fallo "las pruebas borran datos; usa -y para confirmar sin terminal"
  echo "Las pruebas de API y funcionales BORRAN los usuarios de la base de datos local."
  read -r -p "¿Continuar? [s/N] " respuesta
  case "$respuesta" in s|S|si|SI|sí) ;; *) echo "Cancelado."; exit 2 ;; esac
fi

echo "==> Levantando la aplicación"
command -v docker >/dev/null || fallo "no se encontró docker"
(cd "$APP_DIR" && docker compose up --build -d) || fallo "docker compose no pudo levantar la aplicación"

for url in http://localhost:8000/openapi.json http://localhost:5173; do
  intentos=0
  until curl -fs -o /dev/null "$url"; do
    intentos=$((intentos + 1))
    [ "$intentos" -lt 60 ] || fallo "no responde $url"
    sleep 2
  done
done

EVIDENCIAS="$RAIZ/evidencias/$REQ/$(date +%Y-%m-%d_%H%M%S)"
mkdir -p "$EVIDENCIAS" || fallo "no se pudo crear $EVIDENCIAS"
RESUMEN="$EVIDENCIAS/resumen.txt"
TODO_OK=1

anota() { echo "$*" >>"$RESUMEN"; }

# Cuenta los casos de un XML JUnit.
conteo() {
  python3 - "$1" <<'FIN' 2>/dev/null || echo "sin resultados XML"
import sys, xml.etree.ElementTree as ET
casos = list(ET.parse(sys.argv[1]).getroot().iter("testcase"))
fallidos = sum(any(h.tag in ("failure", "error") for h in c) for c in casos)
omitidos = sum(c.find("skipped") is not None for c in casos)
print(f"ejecutadas {len(casos) - omitidos}, aprobadas {len(casos) - omitidos - fallidos}, "
      f"fallidas {fallidos}, omitidas {omitidos}")
FIN
}

# registra <fase> <código de salida> <detalle>
registra() {
  local estado="APROBADA"
  if [ "$2" -ne 0 ]; then estado="FALLIDA"; TODO_OK=0; fi
  anota "$1: $estado ($3)"
}

sin_ejecutar() { anota "$1: NO EJECUTADA ($2)"; TODO_OK=0; }

fase_api() {
  local pruebas="$TEST_DIR/api/tests/$REQ" salida="$EVIDENCIAS/api" codigo
  [ -d "$pruebas" ] || { sin_ejecutar api "no hay pruebas para este requerimiento"; return; }
  mkdir -p "$salida"
  if [ ! -x "$TEST_DIR/api/.venv/bin/python" ]; then
    echo "==> Instalando dependencias de API"
    python3 -m venv "$TEST_DIR/api/.venv" &&
      "$TEST_DIR/api/.venv/bin/python" -m pip install -q -r "$TEST_DIR/api/requirements.txt" ||
      { sin_ejecutar api "falló la instalación de dependencias"; return; }
  fi
  echo "==> Pruebas de API"
  (cd "$TEST_DIR/api" &&
    BASE_URL=http://localhost:8000 ALLOW_DB_TRUNCATE=1 \
      .venv/bin/python -m pytest "tests/$REQ" -v --junitxml="$salida/resultados.xml") 2>&1 |
    tee "$salida/consola.log"
  codigo=${PIPESTATUS[0]}
  registra api "$codigo" "$(conteo "$salida/resultados.xml")"
}

fase_funcionales() {
  local pruebas="$TEST_DIR/functional/tests/$REQ" salida="$EVIDENCIAS/funcionales" codigo
  [ -d "$pruebas" ] || { sin_ejecutar funcionales "no hay pruebas para este requerimiento"; return; }
  mkdir -p "$salida"
  if [ ! -d "$TEST_DIR/functional/node_modules" ]; then
    echo "==> Instalando dependencias funcionales"
    (cd "$TEST_DIR/functional" && npm ci && npx playwright install chromium) ||
      { sin_ejecutar funcionales "falló la instalación de dependencias"; return; }
  fi
  echo "==> Pruebas funcionales"
  (cd "$TEST_DIR/functional" &&
    BASE_URL=http://localhost:5173 API_URL=http://localhost:8000 ALLOW_DB_TRUNCATE=1 SCREENSHOTS=on \
      PLAYWRIGHT_JUNIT_OUTPUT_FILE="$salida/resultados.xml" \
      PLAYWRIGHT_HTML_OUTPUT_DIR="$salida/html" PLAYWRIGHT_HTML_OPEN=never \
      npx playwright test "tests/$REQ/" --trace on --reporter=list,junit,html \
        --output="$salida/capturas_y_trazas") 2>&1 |
    tee "$salida/consola.log"
  codigo=${PIPESTATUS[0]}
  registra funcionales "$codigo" "$(conteo "$salida/resultados.xml")"
}

k6_run() { # <script> <carpeta de salida>
  local args=(run -e "SCENARIO=$ESCENARIO")
  if command -v k6 >/dev/null; then
    (cd "$TEST_DIR/load" && k6 "${args[@]}" -e BASE_URL=http://localhost:8000 \
      --summary-export="$2/$1-$ESCENARIO.json" "scripts/$1.js")
  else
    docker run --rm --user "$(id -u):$(id -g)" --add-host=host.docker.internal:host-gateway \
      -v "$TEST_DIR/load:/load:ro" -v "$2:/salida" -w /load grafana/k6 \
      "${args[@]}" -e BASE_URL=http://host.docker.internal:8000 \
      --summary-export="/salida/$1-$ESCENARIO.json" "scripts/$1.js"
  fi
}

fase_carga() {
  local casos="$RAIZ/casos_de_prueba/$REQ/carga" salida="$EVIDENCIAS/carga" scripts script codigo
  # El script de cada archivo es el de su línea "# Script: <nombre>"; sin ella, el último tramo de su endpoint.
  scripts="$(for f in "$casos"/*.feature; do
    [ -f "$f" ] || continue
    script="$(sed -n 's/^# Script: *//p' "$f" | head -1)"
    if [ -n "$script" ]; then echo "$script"
    else grep -hoE 'Carga de [A-Z]+ /[^[:space:]]+' "$f" | sed 's|.*/||'; fi
  done | sort -u)"
  [ -n "$scripts" ] || { sin_ejecutar carga "no hay casos de carga para este requerimiento"; return; }
  mkdir -p "$salida"
  for script in $scripts; do
    if [ ! -f "$TEST_DIR/load/scripts/$script.js" ]; then
      sin_ejecutar "carga/$script" "falta scripts/$script.js"
      continue
    fi
    echo "==> Carga ($ESCENARIO): $script"
    k6_run "$script" "$salida" 2>&1 | tee "$salida/$script-$ESCENARIO.log"
    codigo=${PIPESTATUS[0]}
    registra "carga/$script" "$codigo" "escenario $ESCENARIO; p95 y errores en $script-$ESCENARIO.log"
  done
}

anota "Requerimiento: $REQ"
anota "Fecha: $(date '+%Y-%m-%d %H:%M:%S') · Commit: $(git -C "$RAIZ" rev-parse --short HEAD 2>/dev/null || echo desconocido)"
anota ""

pide api && fase_api
pide funcionales && fase_funcionales
pide carga && fase_carga

echo
cat "$RESUMEN"
echo
echo "Evidencias: $EVIDENCIAS"
[ "$TODO_OK" -eq 1 ]
