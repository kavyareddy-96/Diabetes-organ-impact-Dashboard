<p align="center">
  <img src="assets/readme_banner.png" alt="Diabetes Complications by Organ" width="100%">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Excel-2A9D8F?style=for-the-badge&logo=microsoftexcel&logoColor=white" alt="Excel">
  <img src="https://img.shields.io/badge/MySQL-E76F51?style=for-the-badge&logo=mysql&logoColor=white" alt="MySQL">
  <img src="https://img.shields.io/badge/Power%20BI-E9A23B?style=for-the-badge&logo=powerbi&logoColor=white" alt="Power BI">
  <img src="https://img.shields.io/badge/No%20Python-0B2A43?style=for-the-badge" alt="No Python">
</p>

<p align="center"><em>An end-to-end analytics project: raw hospital and survey data → clean MySQL model → interactive Power BI dashboard, with Excel statistics and a simulated live feed.</em></p>

<p align="center"><img src="assets/readme_divider.png" width="100%"></p>

## 🎯 What it answers

| | Question |
|---|---|
| 🫀 | Which organs show diabetes complications in hospital patients, and how common are they? |
| ⚖️ | Which risk factors (blood pressure, weight, cholesterol, inactivity, diet, smoking) go with higher diabetes rates? |
| 🥗 | What can people do to lower their risk? (Prevention tips, with sources) |
| 🔬 | How does the heart picture differ between diabetic and non-diabetic people? |
| ⚡ | Can the dashboard update as new records arrive? (Simulated live feed) |

<p align="center"><img src="assets/readme_divider.png" width="100%"></p>

## 🖥️ Dashboard

<p align="center">
  <img src="docs/1-overview.png" alt="Overview page" width="100%">
</p>

<table>
  <tr>
    <td align="center" width="50%"><img src="docs/1b-overview-healthy.png" alt="Overview (healthy view)"><br><sub><b>Overview</b>: organ view, key numbers, care tips</sub></td>
    <td align="center" width="50%"><img src="docs/2-why.png" alt="Why it happens"><br><sub><b>Why it happens</b>: risk factors</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/3-prevention.png" alt="Prevention"><br><sub><b>Prevention</b>: what lowers the risk</sub></td>
    <td align="center"><img src="docs/4-risk-checker.png" alt="Risk Checker"><br><sub><b>Risk Checker</b>: rate for similar patients</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/5-validation.png" alt="Validation"><br><sub><b>Validation</b>: statistical tests</sub></td>
    <td align="center"><img src="docs/6-live-feed.png" alt="Live feed"><br><sub><b>Live feed</b> and About</sub></td>
  </tr>
  <tr>
    <td align="center" colspan="2"><img src="docs/7-heart.png" alt="Healthy vs diabetic heart" width="50%"><br><sub><b>Healthy vs diabetic heart</b></sub></td>
  </tr>
</table>

<p align="center"><img src="assets/readme_divider.png" width="100%"></p>

## 📈 Key findings (association only)

| 🔑 Finding | Number |
|---|---|
| Survey diabetes rate, underweight → obese | **5.4%** → **5.7%** → **11.4%** → **23.4%** |
| Survey baseline | **13.9%** |
| High blood pressure | **24.4%** |
| Obesity (BMI 30+) | **23.4%** |
| High cholesterol | **22.0%** |
| Physical inactivity | **21.1%** |
| Low vegetable intake | **18.0%** |
| Smoking | **16.3%** |
| Complication rate by age (hospital data) | about **12%** under 40 → about **40%** at 60 to 79 |

Chi-square and t-tests in Excel (`excel/validation.xlsx`) support these as real patterns in the data, **not as causes**.

<p align="center"><img src="assets/readme_divider.png" width="100%"></p>

## 🛠️ How it was built

```
Kaggle CSVs ─► Excel Power Query ─► MySQL staging ─► clean tables + views ─► Power BI (7 pages)
                                                         │
                                          Excel statistics (validation)
                                                         │
                                  MySQL Event ─► simulated live feed
```

1. **Excel (Power Query)**: import and clean the raw files, then load them into MySQL staging.
2. **MySQL**: clean and load tables, build dimension tables and reporting views.
3. **Excel (statistics)**: chi-square and t-tests to check the patterns.
4. **Power BI**: relationships, DAX measures, 7 report pages and a custom theme.
5. **Live feed**: a MySQL Event moves held-back records into the fact table every minute, and a Power BI refresh shows the numbers rising.

<details>
<summary><b>📂 SQL scripts (click to open)</b></summary>

<br>

| File | Purpose |
|---|---|
| `01_schema.sql` | Create database and tables |
| `01b_load_staging.sql` | Load raw data into staging |
| `02_clean_load.sql` | Clean data and fill fact and dimension tables |
| `03_views.sql` | Reporting views |
| `04_analysis.sql` | Analysis queries |
| `05_content.sql`, `05b_images.sql` | Tips, reasons and image links |
| `06_live_feed.sql` | Simulated live feed (procedures and event) |
| `06b_live_feed_test.sql` | Test and reset queries for the live feed |

</details>

<details>
<summary><b>⚡ Live feed demo (click to open)</b></summary>

<br>

The feed is created by `sql/06_live_feed.sql` and stays switched off until you run:

```sql
ALTER EVENT ev_live_feed ENABLE;   -- 50 records are added every minute
ALTER EVENT ev_live_feed DISABLE;  -- stop
CALL reset_live_feed();            -- restore the starting state
```

Then refresh the `vw_patient_risk` table in Power BI.

</details>

<p align="center"><img src="assets/readme_divider.png" width="100%"></p>

## 📦 Data

- **Diabetes 130-US hospitals, 1999-2008** (UCI / Cerner, via Kaggle): hospital encounters, used for complications by organ.
- **CDC BRFSS 2015 Diabetes Health Indicators** (via Kaggle): survey data, used for risk factors, weight bands and the heart comparison.
- The raw CSV files are **not** included here. Download them from Kaggle and check each dataset's licence before reuse.

## 🗂️ Power BI file

`powerbi/diabetes_dashboard.pbix` opens in Power BI Desktop with the data saved inside it. It was built on a local MySQL database, so refreshing needs that database: rebuild it with the scripts in `sql/` and update the data source.

<p align="center"><img src="assets/readme_divider.png" width="100%"></p>

## ⚠️ Limitations (please read)

- **Association, not causation.** The dashboard cannot say a factor causes diabetes.
- **"Healthy" means no complication was coded** in the record. It does not prove a person is healthy.
- **Eye complications are under-recorded** in this hospital data (about 0.6% of encounters), so the eye figures are low.
- The hospital data covers **1999 to 2008**, so it may not reflect current care.
- **Type 1 diabetes** is autoimmune and is not caused by lifestyle. The lifestyle tips apply to type 2.
- The **live feed is simulated**: it replays held-back historical records, not real patients.
- Organ images were **generated with AI** for illustration only.

> **Educational only, not medical advice.**

<p align="center"><img src="assets/readme_divider.png" width="100%"></p>

<p align="center">Built by <b>Kavya</b> · Excel · MySQL · Power BI<br><sub>Feedback is welcome.</sub></p>
