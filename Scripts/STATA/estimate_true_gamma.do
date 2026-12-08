/****************************************************************************/
/* Creators: Daniel Bougt, Gagan Ghosh, Heng Liu						 	*/
/* Contact: bougtdaniel@gmail.com										 	*/
/* Description of file: Run this code to estimate the true \gamma.			*/
/*																		  	*/
/* Descripton of locals to set before running the code:					  	*/
/*	models: set this local to include ""APV" "AV"" at the same time, or		*/
/*		only one of them if you want to do it separately.	s				*/
/*	J: the number of sequences in each simulation (data-set) for which the 	*/
/*		estimations are performed.											*/
/*  no_sims: this should match the setting in the GenerateDataRT.m file		*/
/*																		  	*/
/* File dependencies:                                                      	*/
/*   1. '/RT/`model'/Data/bootstrap_estimates_`J'_`no_sims'.dta			  	*/
/*																		  	*/
/* Outputs: the .tex file is saved			                             	*/
/*   1.'dir_path'/RT/`model'/Tests/Table_2_true_gamma_`panel'.tex		    */
/*																		  	*/
/****************************************************************************/


/* Set up - change to your preferences***************************************/

/****************************************************************************/
/* In the paper to generate contents for tables 2:							*/
/*  local models "APV" - heading of panel (a).								*/
/*  local models "AV" - panel b of tables 3.								*/
/*  local J = 2000 - heading of panel (b).									*/
/*  local no_sims = 100 -  panels a and b of table 3.						*/
/****************************************************************************/


/* Set project-directory*/
/* UNCOMMENT IF RUNNING SCRIPT SEPERATELY*/
*local dir_path "YOUR REPLICATION DIRECTORY"
*cd `dir_path'
/*****************************************/ 
 

local models ""APV" "AV""
local J = 2000
local no_sims = 100

foreach model in `models'{
	
	if "`model'"=="APV"{
		local panel "panel_a"
	}
	else{
		local panel "panel_b"
	}
	/* Import data and change variable names */
	clear
	import delimited using "./RT/`model'/Data/`J'_`no_sims'.csv", asdouble

	local varnames ""auction_id" "x_true" "b_1_approx" "G_1_b_1" "x_i" "p_1_approx" "y_1" "pseudo_v" "trim" "simulation""


	local counter = 1
	foreach varname in `varnames'{
		rename v`counter' `varname'
		local counter = `counter' +1

	}

	/* Generate polynomial in x_i*/
	forvalues v=2/20{
		gen x_i_`v' = x_i^`v'
		}

	/* Generate true valuation: pv_true*/
	gen obs = _n
	preserve
	keep obs pseudo_v trim x_true y_1
	keep if trim == 1	
	cap destring pseudo_v, gen(p2)
	cap gen p2 = pseudo_v
	if "`model'" =="APV"{
		gen pv_true = x_true
	}
	else{
		gen pv_true = 2*x_true/3 + y_1/3
	}
	tempfile destringed
	sa `destringed', replace
	restore
	merge 1:1 obs using `destringed'
	drop _merge

	/* Matrix of outputs for each sample restriction*/
	matrix define betas_1 = J(101,1,.)
	matrix define betas_2 = J(101,1,.)
	matrix define betas_3 = J(101,1,.)
	cap drop betas

		forvalues sim = 1/100{
			preserve
			keep if simulation==`sim' & trim==1 /*Restriction (I)*/

			sort pv_true

			qui sum pv_true
			gen cdf = _n/`r(N)'

			gen c_tile_dummy_1 = (cdf>=.16)*(cdf<=.64) /*restriction (II)*/
			gen c_tile_dummy_2 = (cdf>=.12)*(cdf<=.48)  /*restriction (II)*/
			
			
			
			qui regress pv_true x_i* p_1_approx 
			matrix betas_1[`sim'+1,1] = _b[p_1_approx]
			qui regress pv_true x_i* p_1_approx  if c_tile_dummy_1==1
			matrix betas_2[`sim'+1,1] = _b[p_1_approx]'
			qui regress pv_true x_i* p_1_approx  if c_tile_dummy_2==1
			matrix betas_3[`sim'+1,1] = _b[p_1_approx]'
			restore
		}
	clear
	svmat betas_1
	svmat betas_2
	svmat betas_3

	eststo: estpost tabstat betas_* , stat(mean)
	esttab using "./RT/`model'/Tests/Table_2_true_gamma_`panel'.tex", replace cells(betas_11(fmt(2)) betas_21(fmt(2)) betas_31(fmt(2))) mtitle("\gamma") collabels(none)
}
