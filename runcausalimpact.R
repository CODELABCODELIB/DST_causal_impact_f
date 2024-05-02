runcausalimpact <- function(datapath,intpoint) {
  # Imports a Matlab cell array with number of columns = number of participants
  # and number of rows = number of variables, with each cell containing an array of
  # 5 time series arranged in columns.The first time series is the 
  # DST intervention point, and the rest are controls from previous months.Outputs
  # the results of causal impact.
  # Inputs:
  # datapath, the file path of the .mat cell array in the form of a character
  # (string) variable 
  # intpoint, the intervention time point which is used for the causalimpact 
  # analysis
  # Outputs:
  # returns the summary statistics and time series causal impact results 
  # in the form of a nested R list
  # Dependencies: 
  # requires the CausalImpact and R.matlab libraries
  
  impactresults <- list()
  
  # Import the .mat data
  imported_data <- readMat(datapath)
  data <- imported_data[[1]]
  
  # Iterate through each participant (field)
  for (i in 1:ncol(imported_data[[1]]))
  {
    for (j in 1:nrow(imported_data[[1]]))
    {
      
    # Extract data for participant i, variable j
    x <- data[[j,i]]
    x <- x[[1]]
    
    # Determine pre and post intervention periods
    pre.period <- c(1,intpoint-1)
    post.period <- c(intpoint,nrow(x))
    
    # Run causal inference and store results in nested list
    impact <- CausalImpact(x, pre.period, post.period)
    
    
    impactresults <- append(impactresults,list(impact))
    
    }
  }
  
  return (impactresults)

}


