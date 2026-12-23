from pathlib import Path
import altair as alt
import pandas as pd
import streamlit as st

OUT = Path(__file__).resolve().parents[1] / "outputs"
load = lambda n: pd.read_csv(OUT / f"{n}.csv")
st.set_page_config(page_title="Zippto Night Owl", layout="wide")
cube, nights = load("cube"), load("store_nights")

side = st.sidebar
side.header("Filters")
cities = sorted(cube.city.unique())
city = side.multiselect("City", cities, cities)
stores = sorted(cube[cube.city.isin(city)].store_id.unique())
store = side.multiselect("Store (empty = all)", stores)
bands = {"Night 00-03": range(0, 4), "Morning 04-11": range(4, 12),
         "Afternoon 12-17": range(12, 18), "Evening 18-23": range(18, 24)}
band = side.multiselect("Time of day (IST)", list(bands), list(bands))
first, last = side.slider("Week (1 = 3 Aug 2026)", 1, 16, (9, 16))
grp = side.radio("Experiment group", ["All", "free_delivery", "control"])

def keep(t):
    m = t.city.isin(city) & t.week.between(first, last)
    return t[m & t.store_id.isin(store)] if store else t[m]

d = keep(cube)
d = d[d.hour.isin([h for b in band for h in bands[b]])]
if grp != "All":
    d = d[d.grp == grp]
if d.empty:
    st.warning("No orders match these filters.")
    st.stop()
d = d.assign(period=d.hour.lt(4).map({True: "Night", False: "Day"}))
sn = keep(nights)

st.title("Zippto Night Owl: which night stores pay for themselves?")
st.caption("Delivered, cleaned orders. Margin = net revenue - rider - packaging. Store cost is shown separately.")
tot = d[["orders", "gmv", "refunds", "margin", "on_time"]].sum()
night = d[d.period == "Night"]
k = st.columns(4)
k[0].metric("Orders", f"{tot.orders:,.0f}")
k[1].metric("Net GMV", f"₹{(tot.gmv - tot.refunds) / 1e7:.2f} Cr")
k[2].metric("Avg order value", f"₹{tot.gmv / tot.orders:.0f}")
k[3].metric("On-time", f"{100 * tot.on_time / tot.orders:.1f}%")
k = st.columns(4)
k[0].metric("Night share", f"{100 * night.orders.sum() / tot.orders:.1f}%")
k[1].metric("Margin/order before store cost", f"₹{tot.margin / tot.orders:.2f}")
full = grp == "All" and "Night 00-03" in band and night.orders.sum() > 0
k[2].metric("Night margin/order after store cost",
            f"₹{(night.margin.sum() - sn.store_cost.sum()) / night.orders.sum():.2f}" if full else "n/a")
k[3].metric("Refund rate", f"{100 * tot.refunds / tot.gmv:.2f}%")

def bar(t, x, y, color=None):
    enc = dict(x=alt.X(x, sort=None), y=y)
    if color:
        enc["color"] = color
    st.altair_chart(alt.Chart(t).mark_bar().encode(**enc, tooltip=list(t.columns)), width="stretch")

over, shop, hours, exp, ans = st.tabs(["Overview", "Store break-even", "Hours", "Experiment", "Answers"])
with over:
    bar(d.groupby(["week", "period"], as_index=False).orders.sum(), "week:O", "orders:Q", "period:N")
with shop:
    if not full:
        st.info("Select the night band and experiment group 'All' to see store break-even.")
    else:
        s = sn.groupby(["city", "store_id"], as_index=False)[["nights", "store_cost"]].sum()
        s = s.merge(night.groupby("store_id", as_index=False)[["orders", "margin"]].sum(), how="left").fillna(0)
        s["profit"] = s.margin - s.store_cost
        s["orders_per_night"] = s.orders / s.nights
        s["needed_per_night"] = 2300 / (s.margin / s.orders)
        s = s.sort_values("profit")
        st.write(f"**{(s.profit > 0).sum()} of {len(s)}** night stores cover their own cost.")
        bar(s[["store_id", "city", "profit"]], "store_id:N", "profit:Q", "city:N")
        st.dataframe(s.round(1), hide_index=True)
with hours:
    h = d.groupby(["hour", "period"], as_index=False)[["orders", "margin"]].sum()
    h["margin_per_order"] = h.margin / h.orders
    bar(h, "hour:O", "margin_per_order:Q", "period:N")
    bar(h, "hour:O", "orders:Q", "period:N")
with exp:
    st.caption("All cities, since launch, per assigned user. Sidebar filters do not apply here.")
    st.dataframe(load("experiment"), hide_index=True)
with ans:
    st.caption("Fixed answers to the 12 questions. Sidebar filters do not apply here.")
    st.dataframe(load("answers"), hide_index=True)
