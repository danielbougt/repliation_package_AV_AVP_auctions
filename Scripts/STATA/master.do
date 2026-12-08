/****************************************************************************/
/* Creators: Daniel Bougt, Gagan Ghosh, Heng Liu						               	*/
/* Contact: bougtdaniel@gmail.com										                       	*/
/* Description of file: Run this code to replicate the Monte Carlo of the	  */
/*	 regression test (section 5.2) of the paper.							              */
/*																		  	                                  */
/****************************************************************************/

/* Set project-directory*/
local dir_path "YOUR REPLICATION DIRECTORY"
cd `dir_path'

/********************************************************/
/* Estimate coefficients, s.e., N, and range of v_hat	*/
/* Generates data file that is inputs in remainder of 	*/
/* do files.											*/ 
/* Suggestion: Comment this command if already executed */
/********************************************************/

do ./Scripts/STATA/bootstrap_estimates_store.do

/********************************************************/
/* Generate output to Figure 3							*/
/********************************************************/

do ./Scripts/STATA/plot_error_covariances.do

/********************************************************/
/* Generate output to Table 2							*/
/********************************************************/

do ./Scripts/STATA/bootstrap_estimate_CI_calculation.do

do ./Scripts/STATA/estimate_true_gamma.do

/********************************************************/
/* Generate output to Table 3							*/
/********************************************************/

do ./Scripts/STATA/bootstrap_regression_test.do



