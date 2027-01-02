# Monthly Malaria Incidence in Kenya’s 47 Counties

I analysed monthly malaria incidence across Kenya’s 47 counties from **March 2015 to December 2025**. I looked at how incidence varied over time and by county, then compared a few models on 2025 data.

**Dashboard:** [Open the Kenya County Malaria Dashboard](https://01a2d62d-fd43-c370-03a1-ce07bee28586.share.connect.posit.cloud/)

The dashboard runs on Posit Connect Cloud. Select a county to see its 2025 actual and predicted incidence and its full history. You can also switch between two Random Forest prediction settings, view average errors by county, and compare model scores.

📄 [Project report](reports/Mwangi_Stanley_Malaria_Project_Report.pdf) · 📓 [Analysis notebook](notebooks/malaria_incidence_analysis.ipynb) · 🗃️ [Dataset on Zenodo](https://zenodo.org/records/20051237)

## Model results

I trained the models on **May 2015–December 2024** and evaluated them on **January–December 2025**, giving 564 county-month observations in the test set. The Random Forest had the lowest error among the models tested.

| Model | MAE | RMSE |
|---|---:|---:|
| Persistence baseline (last month’s value) | 3.130 | 4.181 |
| County-month average baseline | 3.274 | 3.986 |
| Linear Regression | 2.205 | 2.827 |
| **Random Forest (200 trees)** | **2.095** | **2.702** |

MAE and RMSE are measured in cases per 1,000 population. The table shows the notebook results; the dashboard displays its own model comparison.

## Key findings

- Average annual incidence fell from **13.64 per 1,000 in 2016** (the first full year) to **8.68 in 2025**.
- Average incidence was highest in **June (14.61)** and lowest in **December (5.71)**.
- Precipitation (**r = 0.575**) and NDVI (**r = 0.510**) were positively associated with incidence. Temperature (**r = −0.588**) and ITN coverage (**r = −0.328**) were negatively associated.
- Temperature, ITN coverage, and elevation ranked highest in Random Forest feature importance.

These correlations and feature-importance values do not show that the variables caused changes in malaria incidence.

## Visualisations

### Monthly incidence by county

![Heatmap of average monthly incidence for each county](reports/figures/county_monthly_heatmap.png)

### Homa Bay in 2025

Homa Bay had the highest average incidence over the study period.

![Actual and predicted incidence for Homa Bay in 2025](reports/figures/homa_bay_actual_vs_predicted.png)

### Prediction bias by county

Bias is actual minus predicted. A positive value means the model underpredicted; a negative value means it overpredicted.

![Average Random Forest prediction error by county](reports/figures/county_prediction_bias.png)

## Analysis steps

1. Checked missing values, duplicates, and dates across 6,110 county-month records and 22 variables.
2. Compared incidence by county, month, and year, and looked at its relationship with environmental variables.
3. Added one- and two-month incidence lags for each county.
4. Compared two baselines, Linear Regression, and Random Forest.
5. Measured MAE and RMSE and reviewed errors by month, county, and incidence level.

## Limitations

- The notebook’s Random Forest uses environmental data from the month being predicted. It is not an advance forecast.
- The models were tested on one year only.
- For the 45 observations with incidence of at least 15 per 1,000, MAE was **4.298**, compared with **2.095** overall.
- Correlated predictors make feature importance harder to interpret.
- Mombasa’s recorded elevation (**1,123 m**) looks unusual. I left it unchanged because I could not verify the value.

These results are for analysis, not for making public-health decisions. More testing would be needed before using the models in practice.

## Run the analysis

Install the Python dependencies:

```bash
pip install -r requirements.txt
```

Download the [dataset from Zenodo](https://zenodo.org/records/20051237) and save it as `data/malaria_kenya.xlsx`. Then start the notebook:

```bash
jupyter notebook notebooks/malaria_incidence_analysis.ipynb
```

## Run the dashboard locally

Install `shiny`, `readxl`, `dplyr`, `ggplot2`, and `ranger` in R. From the repository root, run:

```r
shiny::runApp("dashboard")
```

The app looks for the dataset at `data/malaria_kenya.xlsx`.

## Repository structure

```text
├── dashboard/
│   ├── app.R
│   └── data/                 # Dashboard data
├── data/                     # Analysis dataset (download from Zenodo)
├── notebooks/
│   └── malaria_incidence_analysis.ipynb
├── reports/
│   ├── Mwangi_Stanley_Malaria_Project_Report.pdf
│   └── figures/
├── README.md
└── requirements.txt
```

## Data credit

Dataset compiled by Dr. Maurice Wanyonyi, University of Embu. The dataset is available from the [Zenodo record](https://zenodo.org/records/20051237).

## Author

**Mwangi Stanley Kimani**
