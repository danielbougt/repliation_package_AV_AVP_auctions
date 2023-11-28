/****************************************************************************/
/* Creators: Daniel Bougt, Gagan Ghosh, Heng Liu						 	*/
/* Contact: daniel.bougt@gmail.com										 	*/
/* Description of file: Run this code to estimate \hat{\gamma}_sample,     	*/
/*		s.e.(\hat{\gamma})_sample (bootstrapped), N_sample, 				*/
/*		min(\hat{v})_sample, and max(\hat{v})_sample for each simulation	*/
/*		and each sample restriction (I), (II), and (III).					*/
/*																		  	*/
/* Descripton of locals to set before running the code:					  	*/
/*	model: set this local to "APV" if you want to estimate the variables  	*/
/*		for the APV model, and set it to "AV"  if you want to estimate the	*/
/*		 variables for the AV model.										*/
/*	J: the number of sequences in each simulation (data-set) for which the 	*/
/*		estimations are performed.											*/
/*  no_sims: this should match the setting in the GenerateDataRT.m file		*/
/*																		  	*/
/* File dependencies:                                                      	*/
/*   1. 'dir_path'/RT/`model'/Data/Bootstrap/`J'_`no_sims'/`simulation'.csv*/
/*		simulation = 1:no_sims												*/
/*																		  	*/
/* Outputs: the .dta file is saved			                             	*/
/*   1.'dir_path'/RT/`model'/Data/bootstrap_estimates_`J'_`no_sims'.dta     */
/*																		  	*/
/****************************************************************************/

/* Set up - change to your preferences***************************************/

/****************************************************************************/
/* In the paper to generate contents for tables  2 and 3:					*/
/*  local model "APV" - panel a of tables 2 and 3							*/
/*  local model "AV" - panel b of tables 2 and 3							*/
/*  local J = 2000 - panels a and b of tables 2 and 3						*/
/*  local no_sims = 100 - panels a and b of tables 2 and 3					*/
/****************************************************************************/

/* Set project-directory*/

/* UNCOMMENT IF RUNNING SCRIPT SEPERATELY*/
*local dir_path "YOUR REPLICATION DIRECTORY"
*cd `dir_path'
/*****************************************/ 

local models ""APV" "AV""
local J = 2000
local no_sims = 100

/****************************************************************************/
foreach model in `models'{
	/* Create matrix to store outputs for each simulation*/

	matrix define p_I = J(100,5,.) 		/* Restriction (I)*/
	matrix define p_II = J(100,5,.)		/* Restriction (II)*/
	matrix define p_III = J(100,5,.)	/* Restriction (III)*/

	/* Estimation starts here*/
	forvalues simulation = 1/`no_sims'{
		clear
		/* If first time running script - load csv otherwise dta file*/
		if fileexists("./RT/`model'/Data/Bootstrap/`J'_`no_sims'/`simulation'.dta")==1{
		use ./RT/`model'/Data/Bootstrap/`J'_`no_sims'/`simulation'.dta, replace
		}
		else{
		import delimited using ./RT/`model'/Data/Bootstrap/`J'_`no_sims'/`simulation'.csv, asdouble
		sa ./RT/`model'/Data/Bootstrap/`J'_`no_sims'/`simulation'.dta, replace
		}

		/*Rename variables to correct names*/
		local varnames ""auction_id" "pseudo_v" "x_i" "p_1_approx" "trim" "boot""

		gen simulation = `simulation'

		local counter = 1
		foreach varname in `varnames'{
			rename v`counter' `varname'
			local counter = `counter' +1

		}
		
		/* Generate polynomial in x_i*/
		forvalues v=2/20{
			gen x_i_`v' = x_i^`v'
			}
		
		/* Convert pseudo-value variable to numeric. Name it p2*/
		gen obs = _n
		preserve
		keep obs pseudo_v trim
		keep if trim == 1	
		cap destring pseudo_v, gen(p2)
		cap gen p2 = pseudo_v
		
		tempfile destringed
		sa `destringed', replace
		restore
		merge 1:1 obs using `destringed'
		drop _merge


		/*Generate matrix to store estimates for each bootstrap sample and each data restriction*/
		matrix define betas_1 = J(101,4,.)
		matrix define betas_2 = J(101,4,.)
		matrix define betas_3 = J(101,4,.)
		cap drop betas
		forvalues boot = 0/100{
			preserve
			keep if boot==`boot' & trim==1
			/* Create variables that defines data set restrictions*/
			sort p2
			qui sum p2
			gen cdf = _n/`r(N)'
			/* Data restriction (II)*/
			gen c_tile_dummy_1 = (cdf>=.16)*(cdf<=.64)
			/* Data restriction (III)*/
			gen c_tile_dummy_2 = (cdf>=.12)*(cdf<=.48)
			
			
			/* Estimation restriction (I)*/
			qui regress p2 x_i* p_1_approx 
			matrix betas_1[`boot'+1,1] = _b[p_1_approx]
			qui sum p2
			matrix betas_1[`boot'+1,2] = r(N)
			matrix betas_1[`boot'+1,3] = r(min)
			matrix betas_1[`boot'+1,4] = r(max)
			/* Estimation restriction (II)*/
			qui regress p2 x_i* p_1_approx  if c_tile_dummy_1==1
			matrix betas_2[`boot'+1,1] = _b[p_1_approx]'
			qui sum p2 if c_tile_dummy_1==1
			matrix betas_2[`boot'+1,2] = r(N)
			matrix betas_2[`boot'+1,3] = r(min)
			matrix betas_2[`boot'+1,4] = r(max)
			/* Estimation restriction (III)*/
			qui regress p2 x_i* p_1_approx  if c_tile_dummy_2==1
			matrix betas_3[`boot'+1,1] = _b[p_1_approx]'
			qui sum p2 if c_tile_dummy_2==1
			matrix betas_3[`boot'+1,2] = r(N)
			matrix betas_3[`boot'+1,3] = r(min)
			matrix betas_3[`boot'+1,4] = r(max)
			restore
		} 


		svmat betas_1
		svmat betas_2
		svmat betas_3
		
		
		/* Populate output matrices*/
		local counter =1
		forvalues i=1/4{
		qui sum betas_1`i'  if _n==1
		matrix p_I[`simulation',`counter'] = r(mean)
		qui sum betas_2`i' if _n==1
		matrix p_II[`simulation',`counter'] = r(mean)
		qui sum betas_3`i' if _n==1
		matrix p_III[`simulation',`counter'] = r(mean)
		if `i'==1{
		local counter = `counter'+2
		}
		else{
		local counter = `counter'+1
		}
		}
		qui sum betas_11  if _n>1
		matrix p_I[`simulation',2] = r(sd)
		qui sum betas_21 if _n>1
		matrix p_II[`simulation',2] = r(sd)
		qui sum betas_31 if _n>1
		matrix p_III[`simulation',2] = r(sd)
		
	}

	clear
	eststo clear
	svmat p_I
	svmat p_II
	svmat p_III


	/*Give ouputdata correct variable names*/
	local varnames "mean sd N min_v max_v"
	local cells ""
	local counter = 1
	foreach varname in `varnames'{
		rename p_I`counter' `varname'_1
		local counter = `counter' +1
		local cells "`cells' `varname'_1 `varname'_2 `varname'_3"
	}

	local counter = 1
	foreach varname in `varnames'{
		rename p_II`counter' `varname'_2
		local counter = `counter' +1
	}


	local counter = 1
	foreach varname in `varnames'{
		rename p_III`counter' `varname'_3
		local counter = `counter' +1
	}

	/* Save output data*/
	sa ./RT/`model'/Data/bootstrap_estimates_`J'_`no_sims'.dta, replace

}
