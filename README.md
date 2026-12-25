\# Diabetes Complications by Organ: Analytics Dashboard



An end-to-end analytics project built \*\*only with Excel, MySQL and Power BI\*\* (no Python). It explores which diabetes patients had a recorded complication in the eyes, kidneys, nerves or heart, the risk factors linked to diabetes, and how the same data can be updated with a simulated live feed.



> \*\*Educational only, not medical advice. The data shows association, not causation.\*\*



!\[Overview](docs/1-overview.png)



\## What the dashboard answers

\- Which organs show complications in hospital patients, and how common are they?

\- Which risk factors (blood pressure, weight, cholesterol, inactivity, diet, smoking) go with higher diabetes rates?

\- What can people do to lower their risk? (Prevention tips, with sources)

\- How does the heart picture differ between diabetic and non-diabetic people?

\- Can the dashboard update as new records arrive? (Simulated live feed)



\## Pages

| Page | Preview |

|---|---|

| Overview: organ complications, key numbers, care tips | !\[](docs/1b-overview-healthy.png) |

| Why it happens: risk factors | !\[](docs/2-why.png) |

| Prevention | !\[](docs/3-prevention.png) |

| Risk Checker: complication rate for similar patients | !\[](docs/4-risk-checker.png) |

| Validation: statistical tests | !\[](docs/5-validation.png) |

| Live feed and About | !\[](docs/6-live-feed.png) |

| Healthy vs diabetic heart | !\[](docs/7-heart.png) |



\## Data

\- \*\*Diabetes 130-US hospitals, 1999-2008\*\* (UCI / Cerner, via Kaggle): hospital encounters used for complications by organ.

\- \*\*CDC BRFSS 2015 Diabetes Health Indicators\*\* (via Kaggle): survey data used for risk factors, weight bands and the heart comparison.

\- The raw CSV files are \*\*not\*\* included in this repository. Download them from Kaggle and check each dataset's licence before reuse.



\## How it was built

1\. \*\*Excel (Power Query):\*\* import and clean the raw files, then load them into MySQL staging.

2\. \*\*MySQL:\*\* clean and load tables, create dimension tables and views (`sql/` folder).

3\. \*\*Excel (statistics):\*\* chi-square and t-tests to check the patterns (`excel/validation.xlsx`).

4\. \*\*Power BI:\*\* star-style model with DAX measures, 7 report pages and a custom theme.

5\. \*\*Live feed:\*\* a MySQL Event moves held-back records into the fact table every minute. Power BI refresh then shows the numbers rising.



\### SQL files (run in order)

| File | Purpose |

|---|---|

| `01\_schema.sql` | Create database and tables |

| `01b\_load\_staging.sql` | Load raw data into staging |

| `02\_clean\_load.sql` | Clean data and fill fact/dim tables |

| `03\_views.sql` | Reporting views |

| `04\_analysis.sql` | Analysis queries |

| `05\_content.sql`, `05b\_images.sql` | Tips, reasons and image links |

| `06\_live\_feed.sql` | Simulated live feed (procedures and event) |

| `07\_eyes.sql` | Eyes as a fourth organ |



\## Key findings (association only)

\- Survey diabetes rate rises sharply with weight: \*\*5.4%\*\* (underweight), \*\*5.7%\*\* (normal), \*\*11.4%\*\* (overweight), \*\*23.4%\*\* (obese).

\- Against a survey baseline of \*\*13.9%\*\*, diabetes was most common among people with \*\*high blood pressure (24.4%)\*\*, obesity (23.4%), high cholesterol (22.0%), physical inactivity (21.1%), low vegetable intake (18.0%) and smoking (16.3%).

\- Complication rates rise with age in the hospital data, from about \*\*12%\*\* under 40 to about \*\*40%\*\* at 60 to 79.

\- Statistical checks in Excel (chi-square, t-test) support these differences as real patterns in the data, not as causes.



\## Limitations (please read)

\- \*\*Association, not causation.\*\* The dashboard cannot say a factor causes diabetes.

\- \*\*"Healthy" means no complication was coded\*\* in the record. It does not prove a person is healthy.

\- \*\*Eye complications are under-recorded\*\* in this hospital data (about 0.6% of encounters), so the eye figures are low.

\- The hospital data covers \*\*1999 to 2008\*\*, so it may not reflect current care.

\- \*\*Type 1 diabetes\*\* is autoimmune and is not caused by lifestyle. The lifestyle tips apply to type 2.

\- The \*\*live feed is simulated\*\*: it replays held-back historical records, not real patients.

\- Organ images were \*\*generated with AI\*\* for illustration only.



\## Live feed demo

The feed is created by `sql/06\_live\_feed.sql`. It stays switched off until you run:

```sql

ALTER EVENT ev\_live\_feed ENABLE;   -- 50 records are added every minute

ALTER EVENT ev\_live\_feed DISABLE;  -- stop

CALL reset\_live\_feed();            -- restore the starting state

```

Then refresh the `vw\_patient\_risk` table in Power BI.



\## Tools

Excel (Power Query, statistics) · MySQL 8 · MySQL Workbench · Power BI Desktop · MySQL Connector/ODBC



\## Author

Built by \*\*Kavya\*\*.



\## Notes

\- No passwords or tokens are stored in this repository.

\- The Power BI file connects to a local MySQL database. To use it, rebuild the database with the SQL files and update the data source.

