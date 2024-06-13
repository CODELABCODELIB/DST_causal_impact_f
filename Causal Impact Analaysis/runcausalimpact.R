runcausalimpact <- function(sourcefolder,outputfolder,intpoint,datatype,printprogress,startpoint=1) {
  # Takes a file path (string) for a folder containing .mat files containing either daily sleep
  # time or JID data chunked around either spring (march) or autumn (october) DST transition points.
  # Runs all of the data through causalimpact and exports the results in an outputfolder. The intervention
  # point (DST transition point) is determined by intpoint. 
  # 
  # Usage:
  #
  # runcausalimpact(sourcefolder,outputfolder,intpoint)
  #
  # Inputs:
  #
  # sourcefolder = file path of folder containing processed sleep or JID data chunked
  #   around DST points and surrounding months (string)
  #
  # outputfolder = file path of folder where causal impact resolts will be saved (string)
  # 
  # intpoint =  index of the intervention time point (DST transition point) which
  #   is used for the causal impact analysis (integer)
  #
  # datatype =  a string that can be used to only analyze one data type.
  #   ("JID" = only analyze JID data, "sleep" = only analyze sleep data)
  #
  # startpoint = allows user to determine which file in the sequence (integer) 
  #               to start the analysis from. Discovered files are analyzed in 
  #               alphabetical order. (default value = 1)
  #            
  #
  # printprogress =  boolean which determines whether to print progress of analysis 
  #   (TRUE) or not (FALSE)
  #
  # Outputs:
  #
  # for every DST data file found, exports the output of causal impact analysis
  #   as .mat file containing the following fields:
  #
  #
  # .seriesresults = a matrix containing causal impact series output with 
  #   nrow = length of DST chunk * number of variables
  #   and ncol = 14 * number of DST transition points participant has 
  #   for given season.
  #
  # .summaryresults = a matrix containing causal impact summary statistics output with 
  #   nrow = 2 * number of variables and ncol = 15 * number of DST 
  #   transition points participant has 
  #   for given season.
  #
  # .Ncontrols = a vector with length = number of found DST transition points 
  #   in given season for participant, containing the number of controls (int) 
  #   for of each DST
  #
  # .Errors = a 2 column matrix with the indices of causal imapct analyses
  #   that threw errors (column 1 = DST, column 2 = variable)
  #
  # Requires the CausalImpact and R.matlab libraries
  #
  # Matija Čuljak, 2024
  
  # Find .mat data file names
  setwd(sourcefolder)
  
  # Get file names from source folder
  files <- list.files(pattern="(Spring|Autumn)")
  
  # If data type set as sleep, only keep file names containing "Sleep"
  if (grepl("sleep",datatype,ignore.case=TRUE))
  {
    files <- files[grep("Sleep",files)]
  }
  
  # If data type set as JID, only keep file names containing "JID"
  if (grepl("jid",datatype,ignore.case=TRUE))
  {
    files <- files[grep("JID",files)]
  }
  
  
  
  # Iterate through each file/participant
  for (n in startpoint:length(files))
  {
    # Extract and un-nest participant data
    setwd(sourcefolder)
    par <- readMat(files[n])
    par <- par[[1]]
    
    # Pre-allocate empty lists for storing results for each DST transition
    summarypar <- vector(mode='list', length=ncol(par))
    seriespar <- vector(mode='list', length=ncol(par))
    dstcontrols <- vector()
    errors <- matrix(,nrow=0,ncol=2)

    # Iterate through each variable (row) for each found DST (column) of participant
    for (i in 1:ncol(par))
    {
      # Pre-allocate empty output matrices with ncol = ncol of respective CausalImpact outputs
      summaryresults <- matrix(,nrow=0,ncol=15)
      seriesresults <- matrix(,nrow=0,ncol=14)
      
      for (j in 1:nrow(par))
      {
        
        # Extract data for DST i, variable j
        pardata <- par[[j,i]][[1]]
        
        # Determine pre and post intervention periods
        pre.period <- c(1,intpoint-1)
        post.period <- c(intpoint,nrow(pardata))
    
        # Run causal inference while catching errors
        impact <- tryCatch(
          {
            impact <- CausalImpact(pardata, pre.period, post.period, model.args = list(nseasons = 7, season.duration = 1))
          }, # If error found, set summary output as NULL, and save error idx
            error = function(e) {
              impact <- list(summary = NULL)
              errors <<- rbind(errors,c(i,j))
              return(impact)
            }
          )
        
        # If analysis failed, store matrices with all NaNs with dim = causalimpact
        # outputs
        if (is.null(impact$summary))
        {
          summaryres = matrix(data=NA,nrow=2,ncol=15)
          seriesres = matrix(data=NA,nrow=nrow(pardata),ncol=14)
        } else {
        # Otherwise, convert summary and series outputs to matrices with no var names
          summaryres = unname(as.matrix(impact$summary))
          seriesres = unname(as.matrix(impact$series))
        }
    
        # Store results for current DST
        summaryresults <- rbind(summaryresults, summaryres)
        seriesresults <- rbind(seriesresults, seriesres)
        
        if (printprogress)
        {
          print(paste0("Causal Inference run file ", n, " of ", length(files), ", DST ",i, " of ", ncol(par), ", variable ", j, " of ", nrow(par)))
        }
      }
      
      # Save the number of controls for this DST
      dstcontrols[i] <- ncol(pardata) - 1
      
      # Store results for participant
      summarypar[[i]] = summaryresults
      seriespar[[i]] = seriesresults
    }
  
  # If the participant had more than one DST transition point for given season, (i > 1)
  # horizontally bind the columns for each DST season
  summarypar <- do.call(cbind, summarypar)
  seriespar <- do.call(cbind, seriespar)
  
  # Export participant results as .mat file
  setwd(outputfolder)
  filename <- paste("Causalresults_", files[n] , sep = "")
  
  writeMat(filename,seriesresults = seriespar, summaryresults = summarypar, NControls = dstcontrols, Errors = errors)
  
  }
}


