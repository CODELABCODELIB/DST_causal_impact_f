# Impact_of_DST_on_real_world_behaviour_2024

This project explores the impact of daiylight-saving time (DST) on real world smarthone behavior utilizing Causal Impact Analysis to model the effect of DST transitions. This repository includes all
of the code used to process and analyze the smarthone data.

## Getting Started

These instructions will show how to run the code on your local machine.

### Prerequisites

This project requires both Python 3 and R to run the entire analysis pipeline. Python code was built using version Python 3.13.14 and R code was built using version 4.3.2. 

The causal impact analysis was run using the following package in R:
* [CausalImpact](https://google.github.io/CausalImpact/CausalImpact.html)

```
CausalImpact==1.3.0
  bsts==0.9.10
  zoo==1.8.12
  Boom==0.9.15
  BoomSpikeSlab==1.2.6
  xts==0.13.2

R.matlab==v3.7.0
```

### Installing

Downloading this repository will provide all of the scripts and notebooks used to run the analysis.

It has the following file structure:

```
\---data
\---exports
|    2025_03_06_dst_impact_jid.parquet
|    2025_03_06_dst_impact_sleep.parquet
|    README.md
|
\---figures
|  \---final
|       \---assembled
|
|   2025_03_05_age_study_metadata
|   P-CausalImpactAnalysis.ipynb
|   P-PlottingAndStats.ipynb
|   R-CausalImpactAnalysis.ipynb
|   
|   .gitignore
\--
```

data: contains one folder for each participation id, in it one folder for each DST event (date) and in each the results fo the impact analysis. Note that for sleep there is also the raw data (split in interested time period (y_sleep.csv) and counterfactuals (x\\d_sleep.csv)).
figures: contains all figures produced in the python scripts, with sub-directiories for the final plots, as well as assembled figures used in the final paper.
exports: parqeut files containing the analysis output for sleep and JID, see the README.md inside for more detailed info.
2025_03_05_age_study_metadata.csv: metadata known to QuantActions indexed by participation ID: year of birth, gender phone OS.
P-CausalImpactAnalysis: python notebook used to prepare the data used in the causal impact analysis and collect the results (+ plots).
R-CausalImpactAnalysis: R notebook used to run the actual analysis.
P-PlottingAndStats: Following the causal imapct analysis, generates all final analysis results and plots which are reported in the study.

## Running Analysis (WORK IN PROGRESS)

This shows an example of how to run each analysis step. Folder paths relative to the repository file structure are used.

## Authors

* **Matija Čuljak, Utrecht University** - *Author of Python analysis and plotting code*
* **Enea Ceolini, CODELAB, Leiden University** - *Author of Python and R code used to prepare and run the causal impact analysis*
* **Arko Ghosh, CODELAB, Leiden University** - *Additional contribution*


See also the list of [contributors](https://github.com/your/project/contributors) who participated in this project.

## License

## Acknowledgments
