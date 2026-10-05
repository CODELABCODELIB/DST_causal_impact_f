# Causal Impact Analysis of DST events on sleep and behaviour

We have two data exports, one for sleep one for jid, it could have been one but some stuff has the same name so it's better this way

## Sleep
Each row contains one event for one individual, the columns are the following:
- date: YYYY-mm-dd of the DST event
- dst_type: `spring` or `autumn`
- n_counterfactuals: number of counterfactuals available to run the analysis
- pvalue: raw p-value of the causal impact analysis
- fdr.pvalue: fdr-corrected p-value (across all events)
- os_type: `android` or `ios`
- year_of_birth: year of birth
- gender: `M` / `F` / `U`
- age: age at the time of the event, since we only have birth year we take a arbitrary birth date as July 2nd of the birth year (to minimize error on average)
- participation_id: QA participation ID
- point.onset: onset of pointwise effect (as defined by Matija)	
- point.offset: offset of the pointwise effect (as defined by Matija)
- point.positivechange: total positive change of the pointwise effect (as defined by Matija)
- point.negativechange: total negative change of the pointwise effect (as defined by Matija)
- point.effect: 1-D array (1x31) full pointwise effect
- point.effect.lower: 1-D array (1x31) full lower bound of pointwise effect
- point.effect.upper: 1-D array (1x31) full upper bound of pointwise effect
- cum.onset: onset of the cumulative effect (defined as the first day where the cumulative effect bounds exit 0)
- cum.offset: offset of the cumulative effect (defined as the first day where the cumulative effect bounds reenters 0 or 15 if it never does)
- cum.effect.onset: cumulative effect on the onset day
- cum.effect.offset: cumulative effect on the day before the offset (i.e. last significant effect value)
- cum.effect.dstdate: cumulative effect on the first day
- cum.effect.lastday: cumulative effect on the last day
- cum.effect.onset: cumulative effect on the onset day
- cum.effect.offset: cumulative effect on the significant day before offset day
- cum.effect: 1-D array (1x31) full pointwise effect
- cum.effect.lower: 1-D array (1x31) full lower bound of pointwise effect
- cum.effect.upper: 1-D array (1x31) full upper bound of pointwise effect

## JID
- date: YYYY-mm-dd of the DST event
- dst_type: `spring` or `autumn`
- n_counterfactuals: number of counterfactuals available to run the analysis
- os_type: `android` or `ios`
- year_of_birth: year of birth
- gender: `M` / `F` / `U`
- age: age at the time of the event, since we only have birth year we take a arbitrary birth date as July 2nd of the birth year (to minimize error on average)
- participation_id: QA participation ID
- fdr.mask.2d: 1-D (1x2500) pvalues for each pixels fdr-corrected across pixels !!RESHAPE THIS TO 50x50!!
- cum.mask.2d: 1-D (1x2500) valid pixels in terms of fdr p value < 0.05 & onset effect <= 5 && at least 5 valid neighbours !!RESHAPE THIS TO 50x50!!
- cum.effect.dstdate.2d: 1-D (1x2500) cumulative effect on the dst day (first day) for each pixel !!RESHAPE THIS TO 50x50!!
- cum.effect.lastday.2d: 1-D (1x2500) cumulative effect on the last day for each pixel  !!RESHAPE THIS TO 50x50!!
- cum.effect.onset.2d: 1-D (1x2500) cumulative effect on the onset for each pixel  !!RESHAPE THIS TO 50x50!!
- cum.effect.offset.2d: 1-D (1x2500) cumulative effect on the offset for each pixel  !!RESHAPE THIS TO 50x50!!
- cum.onsets.2d: 1-D (1x2500) onset of the cumulative effect (defined as the first day where the cumulative effect bounds exit 0) for each pixel !!RESHAPE THIS TO 50x50!!
- cum.offsets.2d: 1-D (1x2500) offset of the cumulative effect (defined as the first day where the cumulative effect bounds reenters 0 or 15 if it never does) for each pixel !!RESHAPE THIS TO 50x50!!
- point.mask.2d: 1-D (1x2500) valid pixels in terms of fdr p value < 0.05 & onset effect <= 5 && at least 5 valid neighbours !!RESHAPE THIS TO 50x50!!
- point.net.effect.2d: 1-D pointwise net effect as defined by Matija for each pixel (1x2500)!!RESHAPE THIS TO 50x50!!
- point.onsets.2d: 1-D (1x2500) onset of pointwise effect (as defined by Matija) for each pixel !!RESHAPE THIS TO 50x50!!
- point.offsets.2d: 1-D (1x2500) offset of pointwise effect (as defined by Matija) for each pixel !!RESHAPE THIS TO 50x50!!

NOTE: If you are loading this data with MATLAB >= 2022, once vectors have been rehsaped to a 50x50 matrix you need to Transpose them. 
NOTE: For plotting JID you can load the parquet using the notebook in the section Load and Plot
