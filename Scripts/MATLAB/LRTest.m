%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Creators: Daniel Bougt, Gagan Ghosh, Heng Liu							  %
% Contact: bougtdaniel@gmail.com										  %
% Description of file: Run this code to implement the LR test described in%
%       Bougt et al. (2023) using data that has been generated from       %
%       "GenerateDataLR.m".                                               %
%																		  %
% Descripton of variables to set before running the code:				  %
%	APV: set this variable to 0 if you want to perform tests of the AV    % 
%       model and, set it to 1 if you want to peform tests of the APV     %
%       model. The 'APV' variable also defines 'model' variable.          %
%	J: the number of sequences in each data set for which the test is     %
%       performed														  %
%   no_sims: the number of bid-data-sets in the input file used           %
%   c_tile: tau - corresponds to the trimming used in the means test to   %
%       define \underline{B}_xm.                                          %
%   p_groups: the price bins,\underline{B}_xm used for the LR-test. The   %
%       input is a vector of 'm's.                                        %
%   bootstrap_samples: the number of boostrap samples to draw to estimate %
%       the variance of each \hat{\mu}_m.                                 %
%	dir_path: the directory where AV and APV folders are located.         %
%																		  %
% File dependencies:                                                      %
%   1. 'dir_path'/LR/'model'/Data/'J'_'no_sims'.mat	    				  %
%   2. BHHS_test_stat.m                                                   %
%																		  %
% Outputs: the following figures are saved in                             %
%   'dir_path'/LR/'model'/Tests/                                          %
%	    1. B_xm_'number_ps'_J_'J'.tex                                     %
%																		  %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 1.
clear all

%% 2. Set seed for reproducibility
rng(1234)

%% 3. Set up - change to your preferences

% Set project-directory
dir_path = "C:\Users\Daniel\Desktop\BougtetalReplicationPackage";

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% In the paper we use the following to generate the content of table 1:   %
%   APV = 1 - panel a and c                                               %
%   APV = 0 - panel b and d                                               %
%   J = 5000 - panel a and b                                              %
%   J = 2000 - panel c and d                                              %
%																		  %
% panel a and c:                                                          %
% Column:            c1          c2      c3          c4                   %
%       p_groups = {[12,13], [9,12,15], [6,12,18], [6,9,12,15,18]}        %
%																		  %
% panel b and d:                                                          %
% Column:           c1      c2      c3          c4                        %
%       p_groups = {[4,5], [4,5,6], [3,5,7], [3,4,5,6,7]}                 %
%																		  %
%   bootstrap_samples = 100; panel a, b, c, and d                         %
%   c_tile = 20; panel a, b, c, and d                                     %
%   no_sims = 100; panel a, b, c, and d                                   %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

APV = 0;
J = 5000;
p_groups = [12,13];
bootstrap_samples = 100;
c_tile = 20;

no_sims = 100; %this should be the same as in GenerateData.m

%% 4. Load data and set output file name

% Makes sure that output folder exists and create otherwise
if APV == 0
	model = "AV";
	if not(isfolder(strcat(dir_path,'/LR/',model,'/Tests')))
       mkdir(strcat(dir_path,'/LR/',model,'/Tests'));
    end
else
	model = "APV";
    if not(isfolder(strcat(dir_path,'/LR/',model,'/Tests')))
       mkdir(strcat(dir_path,'/LR/',model,'/Tests'));
    end
end

% Load data
input_file_name = strcat(dir_path,'/LR/',model,'/Data/',num2str(J),'_',num2str(no_sims),'.mat');
data = load(input_file_name);
data = data.stored_results;

% Set output file name
number_ps = num2str(p_groups);
number_ps = strrep(number_ps,'  ','_');
output_file_name = strcat(dir_path,'/LR/',model,'/Tests/','B_xms_',number_ps,'_J_',num2str(J),'.tex');

%% 5. Perform LR-tests
no_sims = 100;

tests = zeros(no_sims,2);

for sim = 1:no_sims
   
    all_bids = data(data.simulation==sim,:);

    % Load bootstrapped data
    bootstrap_file_name = strcat(dir_path,'/LR/',model,'/Data/Bootstrap/',num2str(J),'_',num2str(no_sims),'/',num2str(sim),'.mat');
    bootstrap_data = load(bootstrap_file_name);
    bootstrap_data = bootstrap_data.bootstrap_data;

    %Calculate block bootstrap variance matrix based on 'BB_samples' many samples
    
    means = zeros(bootstrap_samples,length(p_groups));
    for boot = 1:bootstrap_samples        
        % Extract all bids from auction with auction_id in the BB_sample 
        large_resample = bootstrap_data(bootstrap_data.boot==boot,:);
        
        % Extract bids from the sample belonging to the p_groups
        BB_sample = large_resample(large_resample.p_group==p_groups(1),:);
        for tbl = 2:length(p_groups)
           tbl_temp = large_resample(large_resample.p_group==p_groups(tbl),:);
           BB_sample = [BB_sample;tbl_temp];
        end
        
        % Calculate (b_m=\underline(b)_{1,1})\(\underline(b)_{m,1})
        perc_min_w = zeros(length(p_groups),1);
        for p = 1:length(p_groups)   
            perc_min_w(p) = min(BB_sample.winner_ctile(BB_sample.p_group==p_groups(p)));    
        end
        b_m = zeros(length(p_groups),1);
        for p = 1:length(p_groups)
           b_m(p) =  100*perc_min_w(1)/perc_min_w(p);
        end
        
        % Calculate G^{-1}_xm(b_m) (by price bin B_xm: the bid corresponding to  
        % b_m percentile of bids in bin B_xm).
        bid_h = zeros(length(p_groups),1);
        for p = 1:length(p_groups)
           bid_h(p) = prctile(BB_sample.bid(BB_sample.p_group==p_groups(p)),b_m(p));       
        end
        
        % Get \overline{B}_xm
        resample_1 = BB_sample(BB_sample.p_group==p_groups(1) & BB_sample.bid<=bid_h(1),:);
        for tbl = 2:length(p_groups)
           tbl_temp = BB_sample(BB_sample.p_group==p_groups(tbl) & BB_sample.bid<=bid_h(tbl),:);
           resample_1 = [resample_1;tbl_temp];
        end
        
        % Get \underline{B]_xm
        resample_1.q_l = zeros(height(resample_1),1);
        resample_1.q_h = zeros(height(resample_1),1);
        for p = 1:length(p_groups)        
            resample_1.q_l(resample_1.p_group==p_groups(p)) = repelem(quantile(resample_1.bid(resample_1.p_group==p_groups(p)),c_tile/100),....
                                                                    sum(resample_1.p_group==p_groups(p)),1);
            resample_1.q_h(resample_1.p_group==p_groups(p)) = repelem(quantile(resample_1.bid(resample_1.p_group==p_groups(p)),(100-c_tile)/100),....
                                                                    sum(resample_1.p_group==p_groups(p)),1);  
        end
        resample_1 = resample_1(resample_1.bid>=resample_1.q_l & resample_1.bid<=resample_1.q_h,:);
        
        % Calculate \hat{\mu}_mb for the bootstrap sample using equation (12) 
        for p = 1:length(p_groups)
           means(boot,p) =  mean(resample_1.pseudo_x(resample_1.p_group==p_groups(p))); 
        end
    end
        
        % Calculate the bootstrap variance matrix used in the LR test
        variance_mat = zeros(length(p_groups),length(p_groups));
        for p = 1:length(p_groups)
            variance_mat(p,p) = var(means(:,p));
        end
    
    % LR-test for sim starts here
    
    % Extract bids from the sample belonging to the p_groups
    sim_sample = data(data.simulation == sim & data.p_group==p_groups(1),:);
    for tbl = 2:length(p_groups)
       tbl_temp = data(data.simulation == sim & data.p_group==p_groups(tbl),:);
       sim_sample = [sim_sample;tbl_temp];
    end
    
    % Calculate b_m=\underline(b)_{1,1}\\underline(b)_{m,1}
    perc_min_w = zeros(length(p_groups),1);
    for p = 1:length(p_groups)   
        perc_min_w(p) = min(sim_sample.winner_ctile(sim_sample.p_group==p_groups(p)));    
    end
    b_m = zeros(length(p_groups),1);
    for p = 1:length(p_groups)
       b_m(p) =  100*perc_min_w(1)/perc_min_w(p);
    end
    
    % Calculate G^{-1}_xm(b_m) (by price bin B_xm: the bid corresponding to  
    % b_m percentile of bids in bin B_xm).
    bid_h = zeros(length(p_groups),1);
    for p = 1:length(p_groups)
       bid_h(p) = prctile(sim_sample.bid(sim_sample.p_group==p_groups(p)),b_m(p));       
    end
    
    % Get \overline{B}_xm. It is important that the sample is appended in 
    % the correct order for the test to be implemented correctly. If the   
    % null H_m1 = H_m2 = ... = H_mn is tested against the alternative
    % H_m1 <= H_m2 <= ... <= H_mn, then the p_group vector must be in the 
    % order [p_group_m1, p_group_m2,...,p_group_mn] so that the sample is
    % appended in the order below.
    sample_1 = sim_sample(sim_sample.p_group==p_groups(1) & sim_sample.bid<=bid_h(1),:);
    for tbl = 2:length(p_groups)
    tbl_temp = sim_sample(sim_sample.p_group==p_groups(tbl) & sim_sample.bid<=bid_h(tbl),:);
        sample_1 = [sample_1;tbl_temp];
    end 
    
    % Implement the LR test from Bartholomew (1959) and Haile et al. (2003)
    tests(sim,:) = BHHS_test_stat(sample_1,'pseudo_x','p_group','bid',c_tile/100,variance_mat);
   
  
end

%% Summarize number rejections of null-hypothesis and print to latex file

test_summary(1,1) = sum(tests(:,1)<=.01);
test_summary(2,1) = sum(tests(:,1)<=.05);
test_summary(3,1) = sum(tests(:,1)<=.1);
test_summary = table(test_summary,'RowNames',{'p<0.01','p<0.05','p<0.1'});

table2latex(test_summary,convertStringsToChars(output_file_name));
