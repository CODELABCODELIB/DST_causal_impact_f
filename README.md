# Impact_of_DST_on_real_world_behaviour_2024

This project explores the impact of daiylight-saving time (DST) on real world smarthone behavior utilizing Bayesian strucutral time-series modelling to infer the causal imapct of DST transitions. This repository includes all
of the code used to process and analyze the smarthone data.

## Getting Started

These instructions will show how to run the code on your local machine.

### Prerequisites

This project requires both MATLAB and R to run the entire analysis pipeline. MATLAB code was built using version R2023b and the the R code was built using version 4.3.2. 

Additional Packages Used:
* [CausalImpact](https://google.github.io/CausalImpact/CausalImpact.html) for running the causal inference analysis
* [R.matlab](https://github.com/HenrikBengtsson/R.matlab) for importing and exporting .mat files in R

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

Downloading this repository will provide all of the functions used to run the analysis which can then be called from local MATLAB and R environments. 

It has the following file structure:

```
|   .gitattributes
|   .gitignore
|   
+---Causal Impact Analaysis
|       runcausalimpact.R
|       
\---Data Preprocessing
        fullpreprocessing.m
        Gather24HourlyJID.m
        getchunkedseries.m
        getdailyjiddates.m
        getdailysleepdates.m
        getdailysleepdur.m
        getdailysleepseries.m
        getdatasummary.m
        getdstinfo.m
        getjiddata.m
        reshapejids.m
        reshapesleep.m
        splitseasons.m
```

## Running Analysis

This shows an example of how to run each analysis step. Folder paths relative to the repository file structure are used where possible. However, all file path strings have to be changed to fit local file structure. 

### 1. Preprocessing

Running the preprocessing in MATLAB takes the raw data from a source folder and exports the processed data for causal impact analysis. Using seperate folders for input and output is recommended. The following is an example for both sleep and JID data, with an 8 hour sleep onset buffer,
four countrols surrounding each identified DST point, as well as 15 days surrounding each extracted time-series. Sleep data is processed and exported all at once, while JID data is processed one file at a time.

```
functionpath = '...\DST_causal_impact_f\Data Preprocessing';
addpath(functionpath)

datatype = "all";
sleepbuffer = 8;
controls = [-3 -2 -1 1 2 3];
chunkdays = 15;
sourcefolder = '\...';
outputfolder = '\...';
printprogress = true;

[sleepspringdata, sleepautumndata] = fullpreprocessing(datatype,sleepbuffer,controls,chunkdays,sourcefolder,outputfolder,printprogress);

```

### 2. Running Causal Inference

Using the processed .mat files from the preprocessing step, this step runs causal inference In R on all identified DST transition points using surrounding months as controls. The following example code runs
causal inference with the DST transition point (intervention point) as time series sample 16 while printing the analysis progress. The source folder should be the same as the output fodler from the preprocessing step,
and a seperate output folder is once again recommeded.

```
library(CausalImpact)
library(R.matlab)

setwd(".../DST_causal_impact_f/Causal Impact Analaysis")
source("runcausalimpact.R")

sourcefolder = "/..."
outputfolder = "/..."
intpoint = 16
datatype = "all"
printprogress = TRUE
startpoint = 1 ; % if starting from the first file. In case of crash change it to pre crash value. 

runcausalimpact(sourcefolder, outputfolder, intpoint, datatype, printprogress, startpoint)```
```
## Authors

* **Matija Čuljak**
* **Arko Ghosh, CODELAB, Leiden University** - *Additonal contribution*
* **Enea Ceolini, CODELAB, Leiden University** - *Author of non-negative matrix factorization code*

See also the list of [contributors](https://github.com/your/project/contributors) who participated in this project.

## License

## Acknowledgments
