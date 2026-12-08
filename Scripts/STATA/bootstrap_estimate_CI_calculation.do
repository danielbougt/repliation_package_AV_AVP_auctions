/****************************************************************************/
/* Creators: Daniel Bougt, Gagan Ghosh, Heng Liu						 	*/
/* Contact: bougtdaniel@gmail.com										 	*/
/* Description of file: Run this code to produce inputs to table 2 in the 	*/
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
/*   1.'dir_path'/RT/`model'/Tests/Table_2_`panel.tex			   		    */
/*																		  	*/
/****************************************************************************/

/* Set up - change to your preferences***************************************/

/****************************************************************************/
/* In the paper to generate contents for tables 2:							*/
/*  local models "APV" - panel a of table 2.								*/
/*  local models "AV" - panel b of tables 2.								*/
/*  local J = 2000 - panels a and b of table 2.								*/		
/*  local no_sims = 100 -  panels a and b of table 2.						*/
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

	if "`model'"=="APV"{
		local panel "panel_a"
	}
	else{
		local panel "panel_b"
	}
	
	clear
	est clear

	use "./RT/`model'/Data/bootstrap_estimates_`J'_`no_sims'.dta", replace



	local varnames "mean sd N min_v max_v"

	foreach varname in `varnames'{
		preserve
		keep `varname'*
		forvalues val=1/3{
		 rename `varname'_`val' v_`val'
		}
		eststo: estpost tabstat v* , stat(mean)
		restore
	}

	esttab, cells(v_1 v_2 v_3) 
	esttab using "./RT/`model'/Tests/Table_2_`panel'.tex", replace cells(v_1(fmt(3)) v_2(fmt(3)) v_3(fmt(3))) mtitle("Mean" "sd" "N" "min $\hat{v}$" "max $\hat{v}$") collabels(none)

}
