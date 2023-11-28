/****************************************************************************/
/* Creators: Daniel Bougt, Gagan Ghosh, Heng Liu						 	*/
/* Contact: daniel.bougt@gmail.com										 	*/
/* Description of file: Run this code to produce inputs to table 3 in the 	*/
/*		paper.																*/
/*																		  	*/
/* Descripton of locals to set before running the code:					  	*/
/*	models: set this local to include ""APV" "AV"" at the same time, or		*/
/*		only one of them if you want to produce outputs separately.			*/
/*	J: the number of sequences in each simulation (data-set) for which the 	*/
/*		estimations are performed.											*/
/*  no_sims: this should match the setting in the GenerateDataRT.m file		*/
/*																		  	*/
/* File dependencies:                                                      	*/
/*   1. '/RT/`model'/Data/bootstrap_estimates_`J'_`no_sims'.dta			  	*/
/*																		  	*/
/* Outputs: the .tex file is saved			                             	*/
/*   1.'dir_path'/RT/`model'/Tests/Table_3_`panel'.tex"					    */
/*																		  	*/
/****************************************************************************/

/* Set up - change to your preferences***************************************/
/****************************************************************************/
/* In the paper to generate contents for tables 3:							*/
/*  local models "APV" - panel a of table 3.								*/
/*  local models "AV" - panel b of tables 3.								*/
/*  local J = 2000 - panels a and b of table 3.								*/		
/*  local no_sims = 100 -  panels a and b of table 3.						*/
/****************************************************************************/

/* Set project-directory*/
/* UNCOMMENT IF RUNNING SCRIPT SEPERATELY*/
*local dir_path "YOUR REPLICATION DIRECTORY"
*cd `dir_path'
/*****************************************/ 




/****************************************************************************/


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

	clear
	est clear 
	
	
	use ./RT/`model'/Data/bootstrap_estimates_`J'_`no_sims'.dta, replace

	/* Define output matrix*/
	matrix define counts= J(6,3,.)

	forvalues data_restriction=1/3{
		preserve
		keep *`data_restriction'
		
		/*Calculate p-values*/
		gen t = mean_`data_restriction'/(sd_`data_restriction')
		gen p = 2*ttail(N_`data_restriction'-22,abs(t)) 
		
		/*H_0: \gamma=0*/
		gen non_zero_90 = (p<.1)*100
		gen non_zero_95 = (p<.05)*100
		gen non_zero_99 = (p<0.01)*100
		
		/*H_0: \gamma<=0*/
		gen positive_90 = (p/2<.1)*(mean_`data_restriction'>0)*100
		gen positive_95 = (p/2<.05)*(mean_`data_restriction'>0)*100
		gen positive_99 = (p/2<.01)*(mean_`data_restriction'>0)*100
		
		/*Generate inputs to output matrix */
		reg non_zero_90
		matrix counts[1,`data_restriction'] = _b[_cons]
		reg non_zero_95
		matrix counts[2,`data_restriction'] = _b[_cons]
		reg non_zero_99
		matrix counts[3,`data_restriction'] = _b[_cons]
		reg positive_90
		matrix counts[4,`data_restriction'] = _b[_cons]
		reg positive_95
		matrix counts[5,`data_restriction'] = _b[_cons]
		reg positive_99
		matrix counts[6,`data_restriction'] = _b[_cons]
		restore
	}

	/* Arrange output matrix to represent a panel in table 3*/
	matrix define counts_2 = counts[1..3,1..3]
	matrix define counts_3 = counts[4..6,1..3]
	matrix define counts_4 = [counts_2,counts_3]
	esttab matrix(counts_4) using "./RT/`model'/Tests/Table_3_`panel'.tex", replace

}



