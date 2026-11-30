# LunaCare PPD Exploratory Data Analysis

[`LunaCare_PPD_EDA.ipynb`](LunaCare_PPD_EDA.ipynb) explores which moods, symptoms, health factors and psychosocial factors are associated with postpartum depression (PPD) risk, and uses the results to justify the inputs LunaCare collects.

## Dataset

*Data for Postpartum Depression Prediction in Bangladesh* (v3), J. F. Raisa & M. S. Kaiser, Mendeley Data, DOI [10.17632/4nznnrk8cg.3](https://doi.org/10.17632/4nznnrk8cg.3), licensed [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).

- `data/PPD_dataset_v3.csv`: 800 anonymous survey responses from women who gave birth within the past 24 months, with item-level EPDS and PHQ-9 answers.
- `data/PPD_Data_Dictionary_v3.csv`: column descriptions.

The outcome is `high_risk = EPDS total ≥ 13`. This is a screening cut-off, not a diagnosis.

## Running it

Run from this folder (the notebook loads `data/PPD_dataset_v3.csv` by relative path). It was run with Python 3.12 and these packages:

```
pip install numpy pandas matplotlib scipy statsmodels scikit-learn xgboost jupyter
```

## Key findings

- **Data quality:** most EPDS items are copies of PHQ-9 items, and the abuse item appears inverted. With the copied items included, the model scores AUC 0.98; without them it scores 0.87.
- **Mood and symptoms are the strongest signals:** fatigue, irritability, appetite change, restlessness and feeling about motherhood all show a dose–response pattern.
- **Relationships and support come next, and they can change.** This supports the family caregiver feature.
- **Health history adds little** predictive value.
- **Four mood/symptom profiles** emerge, with high-risk rates from 18% to 90%.
- **Self-harm thoughts also occur outside the high-risk group** (17% of women who report them score below the cut-off).

See section 14 of the notebook for the full findings and limitations.

## How this relates to LunaCare's production model

The XGBoost model in section 11 is a **baseline trained on one-time survey answers**. It is not the model that ships in the app.

The production model ([`PPDRiskModel`](../../LunaCare/MachineLearning/)) predicts risk from 28 daily signals logged on iPhone and Apple Watch, summarised over a 30-day window (mean, std, min, max, slope, last). The EDA supports the signals the two share: **mood, fatigue, appetite and sleep trouble**. The dataset has no wearable measurements, so it cannot evaluate the heart rate, HRV, sleep stage or activity features.

Some rows in the notebook's "Implications for LunaCare" table (a self-harm safety pathway, an irritability log, a motherhood-feeling prompt) are recommendations for future work, not features that exist in the app today.
