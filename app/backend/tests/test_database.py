import pytest
from sqlalchemy import text

from app.database import build_engine, create_tables


@pytest.fixture
def engine(settings):
    engine = build_engine(settings)
    yield engine
    engine.dispose()


def test_hu_rnf01_01_ca05_la_base_de_datos_es_postgresql_15(engine):
    with engine.connect() as connection:
        version = connection.execute(text("SHOW server_version_num")).scalar_one()

    assert int(version) // 10000 == 15


def test_hu_rnf01_01_ca06_crear_tablas_dos_veces_no_falla(engine):
    create_tables(engine)
    create_tables(engine)
