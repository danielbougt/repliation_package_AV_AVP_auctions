/****************************************************************************************/
/* Creators: Daniel Bougt, Gagan Ghosh, Heng Liu						 				*/
/* Contact: bougtdaniel@gmail.com										 				*/
/* Description of file: Run this code to produce inputs to Figure 3 in the 				*/
/*		paper. Output 1 produces panels (A) and (C), and output 2 produces panels (B)	*/
/*		(C).																			*/
/*																		  				*/
/* Descripton of locals to set before running the code:					  				*/
/*	models: set this local to include ""APV" "AV"" at the same time, or					*/
/*		only one of them if you want to produce outputs separately.						*/
/*	J: the number of sequences in each simulation (data-set) for which the 				*/
/*		estimations are performed.														*/
/*  no_sims: this should match the setting in the GenerateDataRT.m file					*/
/*  local simulation: the simulation from which the data is used to produce the plots.	*/
/*																					  	*/
/* File dependencies:                                   			                   	*/
/*   1. `dir_path'/RT/`model'/Data/`J'_`sims'.csv										*/
/*																		  				*/
/* Outputs: the .pdf files are saved			                           				*/
/*   1. 'dir_path'/RT/`model'/Tests/Figure_3_`panel_1'.pdf							 	*/
/*	 2. 'dir_path'/RT/`model'/Tests/Figure_3_`panel_2'.pdf								*/
/*																		  				*/
/****************************************************************************************/

/* Set up - change to your preferences***************************************/

/****************************************************************************/
/* In the paper to generate contents for Figure 3:							*/
/*  local models "APV" - panels (A) and (B)									*/
/*  local models "AV" - panels (C) and (D)									*/
/*  local J = 2000 - panels (A), (B), (C), and (D).							*/		
/*  local no_sims = 100 - panels (A), (B), (C), and (D).					*/
/* 	local simulation = 1 - panels (A), (B), (C), and (D).					*/
/****************************************************************************/


/* Set project-directory*/
/* UNCOMMENT IF RUNNING SCRIPT SEPERATELY*/
*local dir_path "YOUR REPLICATION DIRECTORY"
*cd `dir_path'
/*****************************************/ 
 

local models ""APV" "AV""
local J = 2000
local no_sims = 100
local simulation = 1
/****************************************************************************/

foreach model in `models'{
	if "`model'"=="APV"{
		local panel_1 "A"
		local panel_2 "B"
	}
	else{
		local panel_1 "C"
		local panel_2 "D"
	}
	/* Import data and change variable names to the correct names*/
	clear
	import delimited using ./RT/`model'/Data/`J'_`no_sims'.csv, asdouble
	local variables ""auction_id"  "x_true"  "b_1_approx"  "G_1_b_1"  "x_i"  "p_1_approx"  "y_1" "pseudo_v" "trim" "simulation""

	local counter = 1

	foreach var in `variables'{
	 rename v`counter' `var'
	 local counter = `counter'+1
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

	/* Calculate the error term*/
	if "`model'"=="APV"{
		gen error = p2 - x_true
	}
	else{
		gen error = p2 -(2*x_true/3+y_1/3)
	}


	/* Generate polynomial in x_i*/
		forvalues v=2/20{
			gen x_i_`v' = x_i^`v'
			}

	keep if simulation == `simulation'

	/* Generate plot for error on pseudo-value*/
	if "`model'"=="APV"{
		twoway (lfit error p2, lcolor(blue)) (scatter error p2,  msymbol(cirlce) msize(vsmall) mcolor("255 153 153")) (scatter error p2 if p2>.18 & p2<1,  msymbol(cirlce) msize(vsmall) mcolor("255 51 51")), ///
			xtitle("pseudo-values") ytitle("error") legend(off)
	}
	else{
		twoway (scatter error p2,  msymbol(cirlce) msize(vsmall) mcolor("255 153 153")) (scatter error p2 if p2>.48 & p2<1.08,  msymbol(cirlce) msize(vsmall) mcolor("255 51 51")) (lfit error p2, lcolor(blue)), ///
			xtitle("pseudo-values") ytitle("error") legend(off)
	}
	graph export ./RT/`model'/Tests/Figure_3_`panel_1'.pdf, replace

	/* Regress error on polynomial in x_i*/
	regress error x_i*

	/*Get the residual from the regression*/
	predict error_hat, residual

	/* Generate plot for the residual error on p1*/
	twoway (scatter error_hat p_1_approx, mcolor(cirlce) msize(vsmall) mcolor("255 51 51")) (lfit error_hat p_1_approx, lcolor(blue)), xtitle("price") ytitle("error-fit(x)") legend(off)
	graph export ./RT/`model'/Tests/Figure_3_`panel_2'.pdf, replace
	graph close
}
