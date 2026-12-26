# Predicting Monthly Malaria Incidence Across Kenya’s 47 Counties

Can past incidence, climate and environmental factors help predict monthly malaria incidence? This independent project tests that question using county data from March 2015 to December 2025.

**Main result:** on unseen 2025 data, Random Forest had a mean absolute error (MAE) of **2.095 cases per 1,000 population**, 33% lower than a persistence baseline and 36% lower than a county-month baseline.

📄 [Project report](reports/Mwangi_Stanley_Malaria_Project_Report.pdf) · 📓 [Notebook](notebooks/malaria_incidence_analysis.ipynb) · 📊 [Dataset](https://zenodo.org/records/20051237)

## Model performance

Trained on May 2015 – December 2024 and tested on January – December 2025 (564 observations). The split is chronological, so the models are never trained on the test year.

| Model | MAE | RMSE |
|---|---:|---:|
| Persistence baseline (last month’s value) | 3.130 | 4.181 |
| County-month average baseline | 3.274 | 3.986 |
| Linear Regression | 2.205 | 2.827 |
| **Random Forest (200 trees)** | **2.095** | **2.702** |

## Key findings

- Average annual incidence fell from 13.64 per 1,000 in 2016 (the first full year) to 8.68 in 2025, a 36.35% decrease.
- Incidence was highest in June (14.61) and lowest in December (5.71).
- Precipitation (r = 0.575) and NDVI (r = 0.510) were positively associated with incidence.
- Temperature (r = −0.588) and ITN coverage (r = −0.328) were negatively associated with incidence.
- Temperature, ITN coverage and elevation had the highest Random Forest feature importance.

These are associations, not proof of cause and effect.

## Visualisations

### Seasonal patterns by county

![Heatmap of average monthly incidence for each county](reports/figures/county_monthly_heatmap.png)

### Actual vs predicted: Homa Bay, 2025

Homa Bay had the highest average incidence over the study period.

![Actual and predicted incidence for Homa Bay in 2025](reports/figures/homa_bay_actual_vs_predicted.png)

### Prediction bias by county

Bias is actual minus predicted: positive values mean underprediction, negative values mean overprediction.

![Average Random Forest prediction error by county](reports/figures/county_prediction_bias.png)

## Method

1. **Data audit:** checked missing values, duplicates and date consistency across 6,110 county-month records and 22 variables.
2. **Exploration:** compared counties, months, years and environmental relationships.
3. **Features:** added one- and two-month incidence lags for each county.
4. **Modelling:** compared two baselines, Linear Regression and Random Forest.
5. **Evaluation:** measured MAE and RMSE, and examined errors by month, county and incidence level.

## Limitations

- Predictions use environmental data from the month being predicted, so they are not advance forecasts.
- The models were tested on one year only.
- Error was higher when incidence was 15 or more per 1,000 (45 observations): MAE 4.298, against 2.095 overall.
- Correlated predictors make feature importance difficult to interpret.
- Mombasa’s recorded elevation (1,123 m) looks anomalous. It was kept unchanged pending verification.

Further validation is needed before any public health use.

## How to run

1. Clone or download this repository.
2. Install the libraries: `pip install -r requirements.txt`
3. Download the Excel dataset from [Zenodo](https://zenodo.org/records/20051237) and save it as `data/malaria_kenya.xlsx`.
4. Run `jupyter notebook notebooks/malaria_incidence_analysis.ipynb` and run all cells.

## Repository structure

```
├── data/                  # local dataset, not committed
├── notebooks/
│   └── malaria_incidence_analysis.ipynb
├── reports/
│   ├── Mwangi_Stanley_Malaria_Project_Report.pdf
│   └── figures/
├── .gitignore
├── README.md
└── requirements.txt
```

## Data credit

Dataset compiled by Dr. Maurice Wanyonyi, University of Embu.

## Author

**Mwangi Stanley Kimani**
