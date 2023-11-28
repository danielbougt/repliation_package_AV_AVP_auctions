# repliation_package_AV_AVP_auctions
Title: Identification Of Interdependent Values In Sequential First-Price Auctions

Authors: Daniel Bougt, Gagan Ghosh, Heng Liu

Journal: International Journal of Industrial Organization

Year: 2023

Contact: bougtdaniel@gmail.com

Date: October, 2023

Software used

	Matlab Version used: 9.14.0.2254940 (R2023a) Update 2
		Add-Ons used: Statistics and Machine Learning Toolbox version 12.5
	Stata Version used: 15.1c
Hardware used

	Operating system: Windows 11 pro
	Processor: i7-8550U CPU @ 1.80GHz
	RAM: 16GB

Description:

This is a replication package for article 'Identification of Interdependent Values in Sequential First-Price Auctions'. It contains all the files and instructions necessary to   replicate the Monte Carlo study performed in subsections 5.1 and 5.2 of the article. The code also enables the user to perform additional tests and to change some parameters of the set-up. Instructions are included below on how to replicate Figures 1, 2 and 3; and the content in Tables 1, 2, and 3.

Subsection 5.1

In order to replicate the Monte Carlo of the LR-test in the article, a user must first generate the data by running the GenerateDataLR.m script. A data set is saved that contains all the simulated Monte-Carlo samples, and one data set is saved for each sample that contains the bootstrap samples. To replicate the findings from the Monte-Carlo study, the user must then run the PlotFigures.m and the LRTest.m scripts to generate the inputs to Figures 1 and 2 and Table 1. We have chosen this division because the data generated in the first step can be sliced in many different ways in the latter step. It is therefore much more efficient to first generate the data and then perform various tests than to do everything in one big step. This also enables the user to choose his or her own slices of the data to see how that changes the test.

However, this can make it somewhat unclear for a researcher how to perform our proposed testing procedure in a single step. We have therefore also included a file where only one data set is simulated and then the testing can be done using that single data set. This can be found in "OneStepTestingProcedure.m".

Subsection 5.2

In order to replicate the Monte Carlo of the Regression Test in the article, a user must first generate the data by running the GenerateDataRT.m script. A data set is saved that contains all the simulated Monte-Carlo samples as both MATLAB data and as a csv, and one data set is saved in csv format for each sample that contains the bootstrap samples (including the full sample with variable boot=0). The user can then run the master.do file to generate the inputs to Figure 3 and Tables 2 and 3. Alternatively the user can run 1. bootstrap_estimates_store.do followed by any of the other scripts.

This replication package contains the following directories and files:

	1. Functions
		BHHS_test_stat.m
		ep_joint_cond_cdf.m
		ep_joint_cond_pdf.m
		ep_kernel.m
		GenerateOneDataSet.m
		lsqisotonic.m
		table2latex.m

	The 'Functions' directory should be added to Mathlab's path before running any script.

	2. Scripts
		MATLAB
			GenerateDataLR.m
			GenerateDataRT.m
			LRTest.m
			PlotFigures.m
			OneStepTestingProcedure.m
		STATA
			bootstrap_estimate_CI_calculation.do
			bootstrap_estimates_store.do
			bootstrap_regression_test.do
			estimate_true_gamma.do
			master.do
			plot_error_covariances.do

Each script contains detailed instructions on how to replicate the Monte-Carlos performed in the paper.
