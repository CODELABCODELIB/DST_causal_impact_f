runcausalimpact <- function(sourcefolder,outputfolder,intpoint) {
  # Takes a file path (string) for a folder containing .mat files with DST time series
  # that are either occurring in spring (march) or autumn(October) as well as
  # either have daily sleep time data or daily JID data. Runs all of the data
  # through causalimpact and exports the results in an outputfolder. The intervention
  # point (DST transition point) is determined by intpoint. 
  # 
  # Usage:
  #
  # runcausalimpact(sourcefolder,outputfolder,intpoint)
  #
  # Inputs:
  #
  # sourcefolder = file path of folder containing DST data in the form of a string
  # 
  # intpoint =  index of the intervention time point (DST transition point) which
  #   is used for the causalimpact 
  #   analysis (integer)
  #
  # Outputs:
  #
  # for every DST data file found, exports the summary statistics as well as model
  # time series of causal inference analysis
  #
  # Requires the CausalImpact and R.matlab libraries
  #
  # Matija Čuljak, 2024
  
  impactresults <- list()
  
  # Import the .mat data
  setwd(sourcefolder)
  files <- list.files(pattern=".mat*")
  
  # Iterate through each file/participant
  for (n in 1:length(files))
  {
  setwd(sourcefolder)
  pardata <- readMat(files[n])
  
  # Iterate through each variable (row) for each found DST (column) of participant
  for (i in 1:ncol(pardata[[1]]))
  {
    for (j in 1:nrow(pardata[[1]]))
    {
      
    # Extract data for DST i, variable j
    pardata <- pardata[[i]][[j]]
    pardata <- pardata[[1]]
    
    # Determine pre and post intervention periods
    pre.period <- c(1,intpoint-1)
    post.period <- c(intpoint,nrow(pardata))
    
    # Run causal inference
    impact <- CausalImpact(pardata, pre.period, post.period)
    
    # Store the summary statistics, estimated time-series and summary descriptions
    if (is.null(impact$summary))
    {
      impact$summary = NaN;
    }
    
    impactresults <- append(impactresults, list(summary = impact$summary,series = impact$series))
    
    }
  }
  
  # Export participant results
  setwd(outputfolder)
  filename <- paste("Causalresults_", files[n] , sep = "")
  writeMat(filename,impactresults = impactresults)
  }
}


