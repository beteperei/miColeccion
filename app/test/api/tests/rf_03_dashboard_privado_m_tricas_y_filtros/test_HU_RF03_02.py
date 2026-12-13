"""HU-RF03-02: metricas del inventario. Casos en casos_de_prueba/.../api/HU-RF03-02.feature."""

import pytest

from clients import items

pytestmark = pytest.mark.api


def apply(*names):
    def decorate(test):
        for name in names:
            test = getattr(pytest.mark, name)(test)
        return test

    return decorate


def metrics(total_items: int, total_investment: float) -> dict:
    return {"total_items": total_items, "total_investment": total_investment}


@apply("happy_path", "smoke", "riesgo_alto")
def test_TC_API_RF03_02_001_totales(add, inventory):
    add("Goku SSJ", cost_price="45.50", quantity="3")
    add("Vegeta", cost_price="10.00", quantity="2")

    assert inventory()["metrics"] == metrics(5, 156.50)


@apply("edge_case", "regresion", "riesgo_alto")
def test_TC_API_RF03_02_002_suma_decimal_exacta(client, token, add, inventory):
    add("Goku SSJ", cost_price="0.10")
    add("Vegeta", cost_price="0.20")

    assert inventory()["metrics"]["total_investment"] == 0.3
    # El texto del JSON tampoco arrastra el error de coma flotante (0.30000000000000004).
    assert "0.30000" not in items.list_(client, token).text


@apply("edge_case", "regresion", "riesgo_medio")
def test_TC_API_RF03_02_003_inventario_vacio(inventory):
    assert inventory()["metrics"] == metrics(0, 0)


@apply("negativo", "smoke", "riesgo_alto")
def test_TC_API_RF03_02_004_sin_items_de_otros(add, inventory, beto):
    add("Goku SSJ", cost_price="5.00")
    add("Naruto", owner=beto, cost_price="100.00", quantity="7")

    assert inventory()["metrics"] == metrics(1, 5.0)


@apply("happy_path", "regresion", "riesgo_medio")
@pytest.mark.parametrize("page", [2, 99])
def test_TC_API_RF03_02_005_la_paginacion_no_cambia_las_metricas(numbered, inventory, page):
    numbered(12)

    assert inventory(page=page, limit=5)["metrics"] == metrics(12, 12.0)


@apply("edge_case", "regresion", "riesgo_medio")
def test_TC_API_RF03_02_006_montos_y_cantidades_maximos(add, inventory):
    for name in ("Goku SSJ", "Vegeta"):
        add(name, cost_price="99999999.99", quantity="9999")

    assert inventory()["metrics"] == metrics(19998, 1999799999800.02)
