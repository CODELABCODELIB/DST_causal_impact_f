# Data and code for DST impact analysis
This data and code should be enough to run the analysis.

- data: contains one folder for each participation id, in it one folder for each DST event (date) and in each the results fo the impact analysis. Note that for sleep there is also the raw data (split in interested time period (y_sleep.csv) and counterfactuals (x\\d_sleep.csv)).
- figures: contains all figures produced in the python scripts, with sub-directiories for the final plots, as well as assembled figures used in the final paper.
- exports: parqeut files containing the analysis output for sleep and JID, see the README.md inside for more detailed info.
- 2025_03_05_age_study_metadata.csv: metadata known to QuantActions indexed by participation ID: year of birth, gender phone OS
- P-CausalImpactAnalysis: to prepare the data use in the analysis and collect the results (+ plots)
- R-CausalImpactAnalysis: R notebook to run the actual analysis, note that you will be able to re-run only the sleep analysis with this code since the raw data from JID is not included in this export.
- P-PlottingAndStats: Following the causal imapct analysis, generates all final analysis results and plots which are reported in the study.