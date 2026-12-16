# 🚗 Milo Drive - Trip & Earnings Analysis

## 📌 Overview
One week (1-7 Aug 2024) of trip, payment and online-time data for 5 drivers. The data is loaded into SQLite and analysed with SQL and Python to build a driver-level summary and a daily view, and to explain the days where earnings behave unexpectedly.

The full write-up (approach, top 3 findings, driver briefs, charts) is in **`Milo-Drive-Trip-and-Earnings-Analysis.pdf`**.

> The source data (`Exercise_1_Analytical_Sample.xlsx`) belongs to Milo Drive and is not included in this repo. It was shared with my submission. To run the notebooks, put it in this folder.

---

## 🛠️ Tech Stack
- **SQL (SQLite)** - joins, views and all aggregations (`SQL_script.sql`)
- **Python (Pandas, Matplotlib)** - loading, checks, utilisation, consistency, charts
- **Excel** - output workbook for the ops team (`driver_summary.xlsx`)

---

## 📂 Project Structure
```
Exercise_1_Analytical_Sample.xlsx    source data (3 sheets) - not in repo, see note above
SQL_script.sql                       views: trip_level, driver_summary, daily_driver, daily_driver_shift
1.Data_Loading_and_Checks.ipynb      load sheets into milo.db, data checks, which column is "earnings"
2.Driver_Summary.ipynb               weekly driver summary, utilisation, earnings per online hour, Chart 1
3.Daily_Trends_and_Anomalies.ipynb   daily view, negative payout days, shift days, shared cars, Charts 2-4, Excel output
charts/                              4 PNG charts
driver_summary.xlsx                  driver summary, daily tables, consistency, definitions
Milo-Drive-Trip-and-Earnings-Analysis.pdf   write-up (presentation)
milo.db                              SQLite database, created by notebook 1 (not in repo)
```

## ▶️ How to run
```
pip install pandas matplotlib openpyxl
```
Put `Exercise_1_Analytical_Sample.xlsx` in this folder, then run the notebooks in order: 1 → 2 → 3. Notebook 1 builds `milo.db` from the Excel file, so every run starts clean.

---

## 📊 Key Numbers

| Metric | Value |
|---|---:|
| Trips completed / requested | 153 / 183 (83.6%) |
| Gross earnings | Rs 49,057 |
| Net payout | Rs 19,575 |
| Cash collected by drivers | Rs 35,793 (80 of 153 trips) |
| Fleet utilisation | 58% |
| Earnings per online hour | Rs 203 |

---

## 🔍 Key Insights
1. **Negative payout days are cash, not losses.** `Paid to you = Your earnings + Cash collected + Toll` on all 321 rows. The 3 negative driver-days (all 5 Aug) had normal earnings. Drivers had collected more cash than the platform owed them.
2. **4723 loses earnings to idle time.** His completion rate (93.8%) and trip value are normal, but his utilisation is 25%, so he makes Rs 109 per online hour against the fleet's Rs 203. At the fleet rate that would be about Rs 3,700 more for the week.
3. **Midnight splits night shifts, and cars are shared.** 20 trips start between 00:00 and 04:00. By shift day (4am-4am), the daily swings of ecd9 and 54ba drop by about 40%. Two cars changed hands on 5 Aug, and the shared car MH46CL5035 was the most used in the fleet.

---

## 📝 Definitions
- **Earnings** = `your_earnings`, **payout** = `paid_to_you` (proven by the identity check in notebook 1)
- **Avg trip value** and **earnings per km** use completed trips only
- **driver_completion_rate** leaves out rider cancellations
- **Online / on-trip time** is d:h:m, saved by Excel as clock time (`02:10:27` = 2 days 10 h 27 min)
- **Shift day** runs from 4am to 4am
- **Driver** = first 4 characters of the driver UUID
