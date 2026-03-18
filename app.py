import streamlit as st
import pandas as pd
from databricks import sql
from databricks.sdk.core import Config

st.set_page_config(page_title="Embotelladora - Portal Regional", layout="wide")

# --- OBO: identidad del usuario real ---
user_token = st.context.headers.get("x-forwarded-access-token")
cfg = Config()
WH_PATH = "/sql/1.0/warehouses/960301858d2768fd"
CAT = "serverless_stable_rtpa_catalog"


def query(sql_text: str) -> pd.DataFrame:
    with sql.connect(
        server_hostname=cfg.host, http_path=WH_PATH, access_token=user_token
    ) as conn:
        with conn.cursor() as cur:
            cur.execute(sql_text)
            return pd.DataFrame(cur.fetchall(), columns=[d[0] for d in cur.description])


# --- Auth check ---
if not user_token:
    st.error("Sin token OBO. Ejecuta esta app dentro de Databricks Apps.")
    st.stop()

try:
    usuario = query("SELECT current_user() AS u")["u"].iloc[0]
except Exception as e:
    st.error(f"Error de conexión: {e}")
    st.stop()

# --- Obtener proyectos autorizados ---
mis_proyectos = query(f"SELECT DISTINCT proyecto FROM {CAT}.seguridad.v_mis_proyectos")["proyecto"].tolist()

if not mis_proyectos:
    st.error("No tienes acceso a ningún proyecto. Contacta a tu administrador.")
    st.stop()

# --- Sidebar ---
st.sidebar.image("https://img.icons8.com/color/96/000000/sparkling-water.png", width=60)
st.sidebar.title("Embotelladora")
st.sidebar.success(f"Usuario: **{usuario}**")

# Solo mostrar las páginas a las que el usuario tiene acceso
paginas = []
if "nba" in mis_proyectos:
    paginas.append("NBA - Next Best Action")
if "lealtad" in mis_proyectos:
    paginas.append("Lealtad")

pagina = st.sidebar.radio("Navegación", paginas)

# --- Página NBA ---
if pagina == "NBA - Next Best Action":
    st.title("NBA - Next Best Action")

    tab_cli, tab_enf, tab_vis = st.tabs(["Clientes", "Enfriadores", "Visitas Preventista"])

    with tab_cli:
        df = query(f"SELECT * FROM {CAT}.nba.v_clientes")
        if df.empty:
            st.warning("Sin acceso a clientes en tu región.")
        else:
            col1, col2, col3 = st.columns(3)
            col1.metric("Clientes", len(df))
            col2.metric("Regiones", df["region"].nunique())
            col3.metric("Canales", df["canal"].nunique())

            canal_sel = st.selectbox("Filtrar canal:", ["Todos"] + sorted(df["canal"].unique().tolist()))
            if canal_sel != "Todos":
                df = df[df["canal"] == canal_sel]
            st.dataframe(df, use_container_width=True, hide_index=True)

            resumen = df.groupby(["region", "canal"]).size().reset_index(name="conteo")
            st.bar_chart(resumen, x="region", y="conteo", color="canal")

    with tab_enf:
        df = query(f"SELECT * FROM {CAT}.nba.v_enfriadores")
        if df.empty:
            st.warning("Sin acceso a enfriadores en tu región.")
        else:
            c1, c2, c3, c4 = st.columns(4)
            c1.metric("Enfriadores", len(df))
            c2.metric("Activos", len(df[df["estado"] == "Activo"]))
            c3.metric("Pureza prom.", f"{df['pureza_pct'].mean():.1f}%")
            c4.metric("Temp. prom.", f"{df['temperatura_actual'].mean():.1f}°C")

            # Alertas
            alertas = df[(df["estado"] != "Activo") | (df["pureza_pct"] < 70) | (df["temperatura_actual"] > 6)]
            if not alertas.empty:
                st.subheader("Alertas")
                for _, row in alertas.iterrows():
                    problemas = []
                    if row["estado"] != "Activo":
                        problemas.append(f"Estado: {row['estado']}")
                    if row["pureza_pct"] < 70:
                        problemas.append(f"Pureza baja: {row['pureza_pct']}%")
                    if row["temperatura_actual"] > 6:
                        problemas.append(f"Temp alta: {row['temperatura_actual']}°C")
                    st.warning(f"**{row['nombre_comercial']}** ({row['ciudad']}) — {', '.join(problemas)}")

            st.dataframe(df, use_container_width=True, hide_index=True)

    with tab_vis:
        df = query(f"SELECT * FROM {CAT}.nba.v_visitas")
        if df.empty:
            st.warning("Sin acceso a visitas en tu región.")
        else:
            c1, c2, c3 = st.columns(3)
            total = len(df)
            cumplidas = df["mision_cumplida"].sum()
            c1.metric("Visitas", total)
            c2.metric("Misión cumplida", f"{cumplidas}/{total}")
            c3.metric("% Cumplimiento", f"{cumplidas/total*100:.0f}%")

            # Por preventista
            st.subheader("Cumplimiento por preventista")
            resumen = df.groupby("preventista").agg(
                visitas=("visita_id", "count"),
                cumplidas=("mision_cumplida", "sum"),
                cajas=("cajas_pedidas", "sum")
            ).reset_index()
            resumen["pct_cumplimiento"] = (resumen["cumplidas"] / resumen["visitas"] * 100).round(0)
            st.dataframe(resumen, use_container_width=True, hide_index=True)

            st.bar_chart(resumen, x="preventista", y="pct_cumplimiento")

# --- Página Lealtad ---
elif pagina == "Lealtad":
    st.title("Programa de Lealtad")

    df = query(f"SELECT * FROM {CAT}.lealtad.v_programa")
    if df.empty:
        st.warning("Sin acceso a datos de lealtad en tu región.")
        st.stop()

    c1, c2, c3, c4 = st.columns(4)
    c1.metric("Clientes en programa", len(df))
    c2.metric("Activos", len(df[df["activo"]]))
    c3.metric("Vol. total (cajas/mes)", df["volumen_cajas_mes"].sum())
    c4.metric("Puntos promedio", f"{df['puntos_acumulados'].mean():,.0f}")

    # Por nivel
    st.subheader("Distribución por nivel")
    nivel_orden = ["Diamante", "Oro", "Plata", "Bronce"]
    resumen_nivel = df.groupby("nivel").agg(
        clientes=("cliente_id", "count"),
        vol_cajas=("volumen_cajas_mes", "sum"),
        puntos_prom=("puntos_acumulados", "mean")
    ).reindex(nivel_orden).reset_index()
    st.dataframe(resumen_nivel, use_container_width=True, hide_index=True)

    col_a, col_b = st.columns(2)
    with col_a:
        st.bar_chart(resumen_nivel, x="nivel", y="clientes")
    with col_b:
        st.bar_chart(resumen_nivel, x="nivel", y="vol_cajas")

    # Detalle
    st.subheader("Detalle de clientes")
    nivel_sel = st.selectbox("Filtrar nivel:", ["Todos"] + nivel_orden)
    df_show = df if nivel_sel == "Todos" else df[df["nivel"] == nivel_sel]
    st.dataframe(df_show, use_container_width=True, hide_index=True)
