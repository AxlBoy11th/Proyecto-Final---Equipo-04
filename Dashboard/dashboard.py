# Dashboard de la papelería - Equipo 4
# Ventas por día contra ganancia, top 10 de productos y productos con poco
# stock. Las cifras salen de las vistas y funciones de la base, solo el
# número de ventas se cuenta directo de la tabla venta.
# La conexión se configura con PGHOST, PGDATABASE, PGUSER y PGPASSWORD.
# streamlit run dashboard.py

import altair
import pandas
import psycopg
import streamlit

streamlit.set_page_config(page_title="Papelería - Dashboard", layout="wide")


def consultar(sentencia, parametros=None):
    with psycopg.connect() as conexion:
        cursor = conexion.execute(sentencia, parametros)
        columnas = [columna.name for columna in cursor.description]
        return pandas.DataFrame(cursor.fetchall(), columns=columnas)


streamlit.title("Papelería - Dashboard de ventas")

ventas_por_dia = consultar("select * from vista_ventas_por_dia order by fecha_venta")
if ventas_por_dia.empty:
    streamlit.info("Todavía no hay ventas registradas.")
    streamlit.stop()

primera_fecha = ventas_por_dia["fecha_venta"].min()
ultima_fecha = ventas_por_dia["fecha_venta"].max()
periodo = streamlit.date_input(
    "Periodo", value=(primera_fecha, ultima_fecha), min_value=primera_fecha, max_value=ultima_fecha
)
# mientras se elige el rango, date_input regresa solo la fecha de inicio
fecha_inicio, fecha_fin = periodo if len(periodo) == 2 else (periodo[0], periodo[0])

totales = consultar("select * from fn_ventas_periodo(%s, %s)", (fecha_inicio, fecha_fin))
numero_de_ventas = consultar(
    "select count(*) as ventas from venta where fecha_venta between %s and %s", (fecha_inicio, fecha_fin)
)
stock_bajo = consultar("select * from fn_productos_stock_bajo()")

total_vendido = float(totales["total_vendido"][0])
ganancia = float(totales["ganancia"][0])
columna_vendido, columna_ganancia, columna_ventas, columna_alertas = streamlit.columns(4)
columna_vendido.metric("Total vendido", f"${total_vendido:,.2f}")
columna_ganancia.metric("Ganancia real", f"${ganancia:,.2f}")
columna_ventas.metric("Ventas", int(numero_de_ventas["ventas"][0]))
columna_alertas.metric("Productos en alerta", len(stock_bajo))

# ventas por día, una barra para el monto y otra para la ganancia
streamlit.subheader("Ingresos por día")
ventas_del_periodo = ventas_por_dia[ventas_por_dia["fecha_venta"].between(fecha_inicio, fecha_fin)]
ventas_en_formato_largo = ventas_del_periodo.melt(
    id_vars="fecha_venta",
    value_vars=["monto_vendido", "ganancia"],
    var_name="concepto",
    value_name="pesos",
).replace({"monto_vendido": "Monto vendido", "ganancia": "Ganancia real"})
ventas_en_formato_largo["pesos"] = ventas_en_formato_largo["pesos"].astype(float)
grafica_por_dia = (
    altair.Chart(ventas_en_formato_largo)
    .mark_bar()
    .encode(
        x=altair.X("yearmonthdate(fecha_venta):T", title="Fecha"),
        xOffset=altair.XOffset("concepto:N", sort=["Monto vendido", "Ganancia real"]),
        y=altair.Y("pesos:Q", title="Pesos"),
        color=altair.Color("concepto:N", title=None, sort=["Monto vendido", "Ganancia real"]),
        tooltip=[
            altair.Tooltip("fecha_venta:T", title="Fecha"),
            altair.Tooltip("concepto:N", title="Concepto"),
            altair.Tooltip("pesos:Q", title="Pesos", format="$,.2f"),
        ],
    )
)
streamlit.altair_chart(grafica_por_dia, use_container_width=True)

columna_top, columna_stock = streamlit.columns(2)

# top 10 por piezas vendidas
with columna_top:
    streamlit.subheader("Top 10 de productos más vendidos")
    top_productos = consultar("select * from vista_top_productos")
    top_productos["piezas_vendidas"] = top_productos["piezas_vendidas"].astype(int)
    grafica_top = (
        altair.Chart(top_productos)
        .mark_bar()
        .encode(
            x=altair.X("piezas_vendidas:Q", title="Piezas vendidas"),
            y=altair.Y("nombre_producto:N", title=None, sort="-x", axis=altair.Axis(labelLimit=250)),
            tooltip=[
                altair.Tooltip("nombre_producto:N", title="Producto"),
                altair.Tooltip("piezas_vendidas:Q", title="Piezas"),
                altair.Tooltip("monto_vendido:Q", title="Monto", format="$,.2f"),
            ],
        )
    )
    streamlit.altair_chart(grafica_top, use_container_width=True)

# agotados en rojo y con 1 o 2 piezas en amarillo
with columna_stock:
    streamlit.subheader("Productos no disponibles o con bajo stock")
    for producto in stock_bajo.itertuples():
        if producto.stock == 0:
            streamlit.error(f"Agotado: {producto.nombre_producto}")
        else:
            streamlit.warning(f"Stock bajo: {producto.nombre_producto}, quedan {producto.stock}")
    if stock_bajo.empty:
        streamlit.success("Todos los productos tienen 3 piezas o más.")
