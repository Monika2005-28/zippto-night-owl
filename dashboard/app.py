from pathlib import Path
import pandas as pd
import streamlit as st

OUT = Path(__file__).resolve().parents[1] / "outputs"
load = lambda n: pd.read_csv(OUT / f"{n}.csv")
w, s, x = load("weekly"), load("store_cost"), load("experiment")

st.set_page_config(page_title="Zippto Night Owl", layout="wide")
st.title("Zippto Night Owl: do late-night orders make money?")
st.caption("Since launch (28 Sep to 22 Nov 2026). Delivered, cleaned orders. Night = 00:00 to 04:00 IST.")

cities = sorted(w.city.unique())
pick = st.multiselect("City", cities, cities) or cities
fee = st.slider("What if: night delivery fee (₹)", 0, 50, 25,
                help="Assumes demand does not change when the fee changes.")
w = w[w.city.isin(pick) & (w.week >= "2026-09-28")]
s = s[s.city.isin(pick)]

g = w.groupby("period")[["orders", "gmv", "refunds", "net_revenue", "rider_cost", "packaging", "on_time"]].sum()
store = s.store_cost.sum()
cm = g.net_revenue - g.rider_cost - g.packaging
cm["night"] -= store
n, d = g.loc["night"], g.loc["day"]
c = st.columns(4)
c[0].metric("Night margin / order", f"₹{cm['night']/n.orders:.2f}")
c[1].metric("Day margin / order", f"₹{cm['day']/d.orders:.2f}")
c[2].metric("Night share of orders", f"{100*n.orders/(n.orders+d.orders):.1f}%")
c[3].metric("Night result, 8 weeks", f"₹{cm['night']/1e5:.2f} lakh")

st.subheader("Night margin per order by city")
night = w[w.period == "night"].groupby("city")[["orders", "net_revenue", "rider_cost", "packaging"]].sum()
night["actual"] = (night.net_revenue - night.rider_cost - night.packaging
                   - s.groupby("city").store_cost.sum()) / night.orders
current_fee = 11.577719  # average night fee actually collected
night[f"at ₹{fee} fee"] = night.actual + fee - current_fee
st.bar_chart(night[["actual", f"at ₹{fee} fee"]], stack=False)

st.subheader("Is it becoming a habit? Weekly night orders")
st.line_chart(w[w.period == "night"].pivot_table(index="week", columns="city", values="orders", aggfunc="sum"))

st.subheader("Night vs day")
t = pd.DataFrame({"Avg order value (₹)": g.gmv / g.orders,
                  "On-time %": 100 * g.on_time / g.orders,
                  "Refund rate %": 100 * g.refunds / g.gmv})
st.dataframe(t.round(2))

st.subheader("Free delivery experiment (all cities, per assigned user)")
st.dataframe(x.set_index("experiment_group")[["users", "night_orders", "night_adopters", "day_orders", "cm_per_user"]].round(4))
st.caption("Margin per user here is before night store cost.")
