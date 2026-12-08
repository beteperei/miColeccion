import pytest

from app.config import DEV_JWT_SECRET, ConfigError, load_settings


def test_hu_rnf01_01_ca10_jwt_secret_se_lee_del_entorno():
    assert load_settings({"JWT_SECRET": "clave-de-prueba"}).jwt_secret == "clave-de-prueba"


@pytest.mark.parametrize(
    "environ",
    [
        {"ENV": "production"},
        {"ENV": "production", "JWT_SECRET": ""},
        {"ENV": "production", "JWT_SECRET": "   "},
        {"ENV": "production", "JWT_SECRET": DEV_JWT_SECRET},
    ],
    ids=["ausente", "vacio", "espacios", "valor-de-desarrollo"],
)
def test_hu_rnf01_01_ca11_produccion_sin_jwt_secret_no_arranca(environ):
    with pytest.raises(ConfigError):
        load_settings(environ)


def test_hu_rnf01_01_ca11_produccion_con_jwt_secret_arranca():
    settings = load_settings({"ENV": "production", "JWT_SECRET": "clave-de-prueba-produccion"})

    assert settings.is_production


def test_hu_rnf01_01_ca11_desarrollo_admite_el_valor_por_defecto():
    assert load_settings({"JWT_SECRET": DEV_JWT_SECRET}).env == "development"


def test_los_secretos_no_aparecen_al_imprimir_la_configuracion():
    settings = load_settings({"JWT_SECRET": "secreto-jwt", "POSTGRES_PASSWORD": "secreto-db"})

    assert "secreto" not in repr(settings)
