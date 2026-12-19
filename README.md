# Wholesale Customer Analytics & Segmentation

**Graduate statistical modeling project | University of Illinois Urbana-Champaign | STAT 448 | December 2026**

An end-to-end SAS analysis of wholesale customer spending, focused on classification, interpretable regression and unsupervised customer segmentation. The business question is how spending patterns can inform customer targeting, inventory planning and product recommendations.

## Results at a glance

| Analysis | Result |
|---|---|
| Binary channel classification | AUC **0.966** in-sample using log Grocery and Detergents/Paper spending; AIC 197.885 |
| Multinomial regional classification | Accuracy 71.82%, equal to the majority-class baseline |
| Fresh spending prediction | Reduced Gamma GLM with log link; in-sample MAE 80.3681 (hundreds of monetary units) |
| Customer segmentation | 3 interpretable K-means clusters; 40.91% of standardized log-spending variation explained |
| Cluster associations | Channel Cramér's V 0.6254; region Cramér's V 0.0564 |

![Spending profile of the three customer segments](cluster_profiles.png)

## Data and methods

The UCI Wholesale Customers dataset includes 440 customers: 298 HoReCa (hotels/restaurants/cafes) and 142 Retail, with Lisbon, Oporto and Other regions. Annual spending on Fresh, Milk, Grocery, Frozen, Detergents/Paper and Delicatessen is scaled to hundreds of monetary units.

The workflow uses:

1. Descriptive statistics and boxplots by distribution channel.
2. Binary logistic regression, backward elimination, log transformations, model fit and influence diagnostics.
3. Multinomial logistic regression and comparison against the majority-class baseline.
4. Multiple linear regression, log-transformed regression with Duan smearing, and Gamma regression with log link; diagnostics, model selection and prediction errors on the original spending scale.
5. Ward hierarchical clustering followed by K-means on six standardized log-spending variables. Compare two-, three-, and four-cluster solutions; use chi-square tests to assess association with channel and region.

## Findings

- HoReCa customers spent more on Fresh and Frozen on average; Retail customers spent more on Grocery, Milk and Detergents/Paper.
- Logistic models distinguished channels far better than the regional classification models. Reducing the binary model to two log predictors lowered AIC from 217.908 to 197.885.
- Gamma GLM produced positive fitted spending and a modestly lower MAE than the original linear model, although the original linear model achieved lower RMSE.
- Three spending profiles were interpretable: packaged goods-oriented (84), fresh/frozen-oriented (205), and broad high-spending (151).

All reported fit and classification performance is **in-sample**, not independently validated. Cluster stability was not tested; spending associations do not establish causality. The findings should support exploratory decision-making rather than be treated as a production-ready predictive system.

## Reproduce the analysis

Use SAS with the statistics and graphics procedures available (including SAS/STAT).

1. Download the public dataset from [UCI Wholesale Customers](https://doi.org/10.24432/C5030X).
2. Create a `data` folder and an `outputs` folder in your working copy.
3. Save the original CSV as `data/Wholesale customers data.csv`. Preserve its original headers (Channel, Region, Fresh, Milk, Grocery, Frozen, Detergents_Paper, Delicassen).
4. In `wholesale_analysis.sas`, set `%let project_root=.;` to the absolute path to your repository on the SAS server or local SAS machine. Do not include enclosing quotation marks.
5. Run `wholesale_analysis.sas` in SAS. The script generates five RTF analysis reports in `outputs/`.

The dataset and full academic report are not redistributed. Local file paths were replaced with a configurable project root; the substantive SAS procedures are preserved from the submitted project. The selected figures and summary tables are based on reported aggregate results.

## Files

- `wholesale_analysis.sas` — complete analysis workflow.
- `cluster_profiles.csv` — aggregate spending profiles, in hundreds of monetary units.
- `cluster_profiles.png` — visual comparison of the three profiles, based on reported means.
- `model_comparison.csv` — reported logistic model fit metrics (AIC, BIC and in-sample AUC).

## Data citation

Cardoso, M. (2014). *Wholesale customers* [Dataset]. UCI Machine Learning Repository. [doi:10.24432/C5030X](https://doi.org/10.24432/C5030X).
