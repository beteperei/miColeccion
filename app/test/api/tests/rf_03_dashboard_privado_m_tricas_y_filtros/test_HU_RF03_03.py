"""HU-RF03-03: filtrar y buscar. Casos en casos_de_prueba/.../api/HU-RF03-03.feature."""

import pytest

from assertions import assert_status
from clients import items
from schemas import auth
from schemas import items as schemas

pytestmark = pytest.mark.api


def apply(*names):
    def decorate(test):
        for name in names:
            test = getattr(pytest.mark, name)(test)
        return test

    return decorate


def names(body: dict) -> list:
    return [row["name"] for row in body["items"]]


@pytest.fixture(autouse=True)
def background(add):
    """Antecedentes de la historia."""
    add("Goku SSJ", category="Figuras")
    add("Gokú Ultra", category="Cartas")
    add("Vegeta", category="Figuras")


@pytest.fixture
def search(client, token):
    """GET /api/items con la cadena de consulta tal como figura en el caso."""
    def get(query: str) -> dict:
        return assert_status(items.list_(client, token, query=query), 200, schemas.LIST_200)

    return get


@apply("happy_path", "smoke", "riesgo_alto")
def test_TC_API_RF03_03_001_busqueda_parcial_sin_mayusculas(search):
    assert names(search("search=gOkU")) == ["Goku SSJ", "Gokú Ultra"]


@apply("happy_path", "smoke", "riesgo_alto")
@pytest.mark.parametrize("category, expected", [
    ("Figuras", ["Goku SSJ", "Vegeta"]),
    ("Cómics", ["Batman"]),
    ("Cartas", ["Gokú Ultra"]),
    ("Videojuegos", ["Zelda"]),
    ("Otros", ["Muñeco"]),
])
def test_TC_API_RF03_03_002_filtro_por_categoria(add, inventory, category, expected):
    for name, value in [("Muñeco", "Otros"), ("Batman", "Cómics"), ("Zelda", "Videojuegos")]:
        add(name, category=value)

    assert names(inventory(category=category)) == expected


@apply("happy_path", "regresion", "riesgo_medio")
def test_TC_API_RF03_03_003_busqueda_y_categoria(search):
    body = search("search=gok&category=Figuras")

    assert names(body) == ["Goku SSJ"] and body["total_results"] == 1


@apply("happy_path", "regresion", "riesgo_alto")
@pytest.mark.parametrize("query", ["category=Cartas", "search=vege", "search=zzz"])
def test_TC_API_RF03_03_004_metricas_sin_cambios_al_filtrar(search, inventory, query):
    expected = {"total_items": 3, "total_investment": 3.0}

    assert inventory()["metrics"] == expected
    assert search(query)["metrics"] == expected


@apply("negativo", "regresion", "riesgo_medio")
def test_TC_API_RF03_03_005_sin_coincidencias(search):
    body = search("search=zzz")

    assert body["items"] == [] and body["total_results"] == 0


@apply("negativo", "regresion", "riesgo_medio")
@pytest.mark.parametrize("category", ["Monedas", "figuras", "FIGURAS", "Comics"])
def test_TC_API_RF03_03_006_categoria_invalida(client, token, category):
    response = items.list_(client, token, params={"category": category})

    # Con una union de tipos, el ultimo elemento de `loc` es el nombre del tipo, no el parametro.
    body = assert_status(response, 422, auth.VALIDATION_422)
    assert {tuple(error["loc"][:2]) for error in body["detail"]} == {("query", "category")}


@apply("happy_path", "regresion", "riesgo_medio")
@pytest.mark.parametrize("text, expected", [
    ("goku", "Gokú Ultra"), ("Gokú", "Goku SSJ"), ("muneco", "Muñeco"), ("MUÑECO", "Muñeco"),
    ("niño", "Nino"),
])
def test_TC_API_RF03_03_007_busqueda_sin_tildes(add, inventory, text, expected):
    add("Muñeco", category="Otros")
    add("Nino", category="Otros")

    assert expected in names(inventory(search=text))


@apply("edge_case", "regresion", "riesgo_medio")
def test_TC_API_RF03_03_008_espacios_en_los_extremos(search):
    assert names(search("search=%20%20vege%20%20")) == ["Vegeta"]


@apply("edge_case", "regresion", "riesgo_medio")
@pytest.mark.parametrize("query", ["search=", "search=%20%20%20", "category="])
def test_TC_API_RF03_03_009_parametros_vacios(search, query):
    assert search(query)["total_results"] == 3


@apply("negativo", "regresion", "riesgo_alto")
@pytest.mark.parametrize("query", ["search=%25", "search=_"], ids=["porcentaje", "guion_bajo"])
def test_TC_API_RF03_03_010_comodines_sin_coincidencias(search, query):
    assert search(query)["items"] == []


@apply("happy_path", "regresion", "riesgo_medio")
def test_TC_API_RF03_03_011_total_results_filtrado(search):
    assert search("category=Figuras")["total_results"] == 2


@apply("happy_path", "regresion", "riesgo_medio")
@pytest.mark.parametrize("text, expected", [
    ("%", "100% Original"), ("_", "Set_A"), ("\\", "C:\\Retro"), ("'", "O'Neil"),
    ('"', 'Taza "Pop"'),
], ids=["porcentaje", "guion_bajo", "barra_invertida", "apostrofo", "comillas"])
def test_TC_API_RF03_03_012_caracteres_especiales_como_texto(add, inventory, text, expected):
    for name in ["100% Original", "Set_A", "C:\\Retro", "O'Neil", 'Taza "Pop"']:
        add(name)

    assert names(inventory(search=text)) == [expected]


@apply("negativo", "regresion", "riesgo_alto")
@pytest.mark.parametrize("text", ["' OR '1'='1", "'; DROP TABLE items; --", "\x00"],
                         ids=["sql_or", "sql_drop", "caracter_nulo"])
def test_TC_API_RF03_03_013_busqueda_hostil(inventory, text):
    assert inventory(search=text)["items"] == []
    assert inventory()["total_results"] == 3


@apply("negativo", "smoke", "riesgo_alto")
@pytest.mark.parametrize("query", ["search=dorado", "category=Figuras",
                                   "search=goku&category=Figuras"])
def test_TC_API_RF03_03_014_sin_items_de_otro_usuario(add, search, beto, query):
    add("Goku Dorado", owner=beto, category="Figuras")

    assert "Goku Dorado" not in names(search(query))


@apply("edge_case", "regresion", "riesgo_medio")
def test_TC_API_RF03_03_015_resultado_filtrado_paginado(numbered, search):
    numbered(5, category="Figuras")

    body = search("category=Figuras&limit=5&page=2")

    assert names(body) == ["Item 05", "Vegeta"] and body["total_results"] == 7
