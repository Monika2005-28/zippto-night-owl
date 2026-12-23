# Zippto Night Owl: are late-night orders making or losing money?

**Author:** Challagali Monika, B.Tech Data Science, Bapatla Engineering College

- Live dashboard: https://zippto-analytics.streamlit.app/
- Report (CFO memo):https://github.com/Monika2005-28/zippto-night-owl/blob/main/report/cfo_memo.md

## Problem
Zippto, a 10-minute grocery app, started midnight-to-4 AM delivery in 4 cities and waived the fee for a random half of users. This project tests whether nights lose money or build a habit.

## Finding
Nights lose money: **-₹21.52 per order** against **+₹97.17** by day, about ₹6.32 lakh in 8 weeks.

## Dashboard
Sidebar filters: city, store, time of day, week and experiment group. Tabs: Overview, Store break-even, Hours, Experiment, Answers.

## Store-level finding
Only **1 of 16** night stores (SBEN01, about +₹637 in 8 weeks) covers its own ₹2,300 nightly cost. All Gurugram and Hyderabad night stores lose more than ₹60,000 each.

## Data (not included in this repo)
| File | Contents |
|---|---|
| orders.csv | 340,249 raw rows, 3 Aug to 22 Nov 2026 |
| customers.csv | 42,000 customers |
| stores.csv | 28 stores, 16 night-enabled |
| riders.csv | 240 riders |
| experiment_assignment.csv | 21,098 free delivery, 20,902 control |
| cost_sheet.json, cost_rider_by_hour.csv | margin and costs |

## Definitions
- Night: 00:00 to 04:00 IST. Day: all other hours.
- Since launch: from 28 Sep 2026, 00:00 IST.
- Net revenue: 22% of (GMV - discount) + delivery fee.
- Contribution margin: net revenue - rider - packaging (₹7) - night store cost (₹2,300 per night store per night).

## Cleaning
1. Converted 102,224 UTC rows to IST.
2. Mapped 13 city spellings to 4 cities.
3. Removed 3,702 duplicate rows.
4. Excluded test, cancelled and refund rows from the order count; refunds are joined to their original order.

Result: **316,981 delivered orders**.

## Answers (Q2 to Q9 and Q12 are since launch)
| # | Question | Answer |
|---|---|---|
| 1 | Delivered orders, 16 weeks | 316,981 |
| 2 | Net GMV by city | Bengaluru ₹3,21,23,772; Mumbai ₹2,91,64,027; Gurugram ₹1,70,17,373; Hyderabad ₹1,68,15,853 |
| 3 | Night share of orders | 16.89% |
| 4 | Average order value, night / day | ₹475.08 / ₹575.30 |
| 5 | On time, night / day | 80.31% / 66.58% |
| 6 | Margin per order, night / day | -₹21.52 / ₹97.17 |
| 7 | Most negative night margin | Hyderabad, -₹52.14 |
| 8 | Night repeat rate | 85.72% |
| 9 | Refund rate, night / day | 2.72% / 1.81% |
| 10 | Duplicate rows removed | 3,702 |
| 11 | Raw UTC rows | 102,224 |
| 12 | Night orders per user, free / control | 0.7467 / 0.6501, lift 14.85% |

## Recommendation
End the fee waiver, test a ₹25 night fee, and trial fewer night stores in Gurugram and Hyderabad.

## Limitations
- Q6 does not deduct refunds. Deducting them gives about -₹34 (night) and ₹87 (day).
- Fee and store scenarios are untested estimates.
- Only 8 weeks of post-launch data.

## Tools
Python, DuckDB SQL, pandas, Streamlit

## Project structure
- `sql/`: cleaning, questions, experiment and dashboard queries
- `run_analysis.py`: runs the SQL
- `outputs/`: answers with queries, dashboard data
- `dashboard/app.py`: Streamlit app
- `report/cfo_memo.md`: CFO memo

## How to run
1. Put the dataset files in `data/`.
2. `pip install -r requirements.txt`
3. `python run_analysis.py`
4. `streamlit run dashboard/app.py`

## License
Code is under the MIT License (see `LICENSE`). The Zippto dataset belongs to its provider and is not covered.
