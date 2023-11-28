%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Creators: Daniel Bougt, Gagan Ghosh, Heng Liu							  %
% Contact: daniel.bougt@gmail.com										  %
% Description of file: This script is meant to be a 'recipe' for how to   %
%   implement the LR-test-procedure that is outlined in section 5. It     %
%   first generates three related data-sets. The first is a data-set with %
%   prices in the first auction of each sequence. The second is a data-set%
%   with bids from the first auction of each sequence. The third is a     %
%   data-set with bids from the second auction of each sequence. It then  %
%   gives detailed instructions on how to calculate the test-statistic.   %
%																		  %
%   The data is generated using the example in section 5.1 of the paper:  %
%   X_is = T_sY_i                                                         %
%   T_s ~ U[0,1]                                                          %
%   Y_1 ~ U[0,1]                                                          %
%   APV: V(X_is,x_-is) = X_is                                             %
%   AV: V(X_is,x_-is) = (X_1s+ X_2s + X_3s)/3                             %
%																		  %
% File dependencies: the following functions must be added to your path   %
%	1. ep_joint_cond_pdf.m												  %
%	2. ep_joint_cond_cdf.m												  %
%   3. GenerateOneDataSet.m                                               %
%   4. BHHS_test_stat.m                                                   %
%																		  %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% 1.

clear all

%% 2.  Set seed for reproducibility

rng(1234)

%% 3. Set up - change to your preferences

APV = 0;
J = 2000;
X_S = 10;
tau = 20;
B_xs_for_testing = [2,5,8];
BB_samples = 100;

%% 4. Generate bid data

[bid_1_data, bid_2_data, price_data] = GenerateOneDataSet(APV,J);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% bid_1_data variables:                                                   %
%   bidder                                                                %
%   sequence_id                                                           %
%   x - bidder's initial signal. Unobserved by the econometrician.        %
%   bid_1 - bid in auction 1                                              %
% Comment: the data is stacked where rows 1:J consists of the winning bid %
%   in auction 1 of sequence_id 1:J; rows J+1:2J consists of the lowest   %
%   bid in auction 1 of sequence_id 1:J; rows 2J+1:3J consists of the     %
%   second bid in auction 1 of sequence_id 1:J.                           %
%																		  %
% bid_2_data variables                                                    %
%   bidder                                                                %
%   sequence_id                                                           %
%   x - bidder's initial signal. Unobserved by the econometrician.        %
%   bid_2 - bid in auction 2                                              %
% price_data variables                                                    %
%   sequence_id                                                           %
%   p_1 - price in auction 1                                              %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    

%% 5. Collect bid_2_data and price_data and estimate eq. (8) and (9)

% Create data set with bidder, sequence_id, bid_2
estimation_data = bid_2_data(:,["bidder","sequence_id","bid_2"]);
estimation_data.highest_other_bid = [bid_2_data.bid_2((J+1):2*J); bid_2_data.bid_2(1:J)];
estimation_data.price = [price_data.p_1; price_data.p_1];

% Add estimate of G(highest_other_bid, bid_2, price) - equation (8)
G_bho_b2_p = ep_joint_cond_cdf(estimation_data(:,["bid_2","highest_other_bid","price"]));
estimation_data.G = G_bho_b2_p.F_x_x_cond;

% Add estimate of g(highest_other_bid, bid_2, price) - equation (9)
g_bho_b2_p = ep_joint_cond_pdf(estimation_data(:,["bid_2","highest_other_bid","price"]));
estimation_data.g = g_bho_b2_p.f_x_x_cond;

%% 6. Calculate pseudo-value using equation (6)

estimation_data.pseudo_value = estimation_data.bid_2 + estimation_data.G./estimation_data.g;

%% 7. Calculate percentile of price in auction 1 
    price_data.price_ctiles = zeros(J,1);
    for j = 1:J
        B_xm = price_data.p_1(j);
        nless = sum(price_data.p_1<B_xm);
        nequal = sum(price_data.p_1==B_xm);
        price_data.price_ctiles(j) = 100*(nless+.5*nequal)/height(price_data);
    end
    estimation_data.price_ctile = [price_data.price_ctiles;price_data.price_ctiles];

    clear B_xm nless nequal j

%% 8. Calculate percentile of winning bid in auction 1

    bid_1_data.bid_ctiles = zeros(3*J,1);
    for i = 1:3*J
        bid = bid_1_data.bid_1(i);
        nless = sum(bid_1_data.bid_1<bid);
        nequal = sum(bid_1_data.bid_1==bid);
        bid_1_data.bid_ctiles(i) = 100*(nless+.5*nequal)/height(bid_1_data);
    end
    estimation_data.winning_bid_ctile = [bid_1_data.bid_ctiles(1:J);bid_1_data.bid_ctiles(1:J)];
    
    clear bid nless nequal i
%% 9. Get bandwidths used in estimation of (8) and (9)

    estimation_data.h = g_bho_b2_p.bw;
    estimation_data.h_p = g_bho_b2_p.bw_x_2;

%% 10. Get min and max prices in auction 1

	estimation_data.min_price = repelem(min(estimation_data.price),J*2,1);
    estimation_data.max_price = repelem(max(estimation_data.price),J*2,1);

%% 11. Assign observations to price bins, B_x.

    estimation_data.p_trim = (estimation_data.price>=estimation_data.min_price+estimation_data.h_p ...
                                & estimation_data.price<=estimation_data.max_price-estimation_data.h_p);

    p_groups = linspace(min(estimation_data.price_ctile(estimation_data.p_trim==1)),...
                max(estimation_data.price_ctile(estimation_data.p_trim==1)),X_S+1);
    estimation_data.B_x = zeros(J*2,1);  
    for B_xm = 1:X_S
        estimation_data.B_x(estimation_data.price_ctile>=p_groups(B_xm) & estimation_data.price_ctile<p_groups(B_xm+1)) = B_xm;
    end
    
    clear p_groups

 %% 12. Generate bootstrap data
 bootstrap_data = zeros(J*2*BB_samples, width(estimation_data));
 bootstrap_data = array2table(bootstrap_data);
 bootstrap_data.Properties.VariableNames = estimation_data.Properties.VariableNames;
 bootstrap_data.boot = zeros(J*2*BB_samples,1);
 
 for boot=1:BB_samples
     boot_start = (boot-1)*(J*2)+1;
     boot_end = (J*2)*boot;
     bootstrap_data.boot(boot_start:boot_end) = repelem(boot,J*2);
     bootstrap_draws = randi(J,J,1);
     
     % Get price data
     price_data_2 = zeros(J,3);
     price_data_2 = array2table(price_data_2);
     price_data_2.Properties.VariableNames = price_data.Properties.VariableNames;
     price_data_2.sequence_id = bootstrap_draws;
     price_data_2.p_1 = price_data.p_1(bootstrap_draws);

     % Get bid_1 data
     bid_1_data_2 = zeros(J*3,3);
     bid_1_data_2 = array2table(bid_1_data_2);
     bid_1_data_2.Properties.VariableNames = bid_1_data(:,[2,4,5]).Properties.VariableNames;
     bid_1_data_2.sequence_id = [bootstrap_draws;bootstrap_draws;bootstrap_draws];
     bid_1_data_2.bid_1 = [bid_1_data.bid_1(bootstrap_draws);bid_1_data.bid_1(J+bootstrap_draws);bid_1_data.bid_1(2*J+bootstrap_draws)];

     % Create bootstrap data set with bidder, sequence_id, bid_2
     estimation_data_2 = bid_2_data([bootstrap_draws,J+bootstrap_draws],["bidder","sequence_id","bid_2"]);
     estimation_data_2.highest_other_bid = [bid_2_data.bid_2(J+bootstrap_draws); bid_2_data.bid_2(bootstrap_draws)];
     estimation_data_2.price = [price_data.p_1(bootstrap_draws); price_data.p_1(bootstrap_draws)];

     % Add estimate of G(highest_other_bid, bid_2, price) - equation (8)
     G_bho_b2_p = ep_joint_cond_cdf(estimation_data_2(:,["bid_2","highest_other_bid","price"]));
     estimation_data_2.G = G_bho_b2_p.F_x_x_cond;

     % Add estimate of g(highest_other_bid, bid_2, price) - equation (9)
     g_bho_b2_p = ep_joint_cond_pdf(estimation_data_2(:,["bid_2","highest_other_bid","price"]));
     estimation_data_2.g = g_bho_b2_p.f_x_x_cond;
     
     % Calculate pseudo-value
     estimation_data_2.pseudo_value = estimation_data_2.bid_2 + estimation_data_2.G./estimation_data_2.g;

     % Calculate percentile of price in auction 1
     for j = 1:J
        B_xm = price_data_2.p_1(j);
        nless = sum(price_data_2.p_1<B_xm);
        nequal = sum(price_data_2.p_1==B_xm);
        price_data_2.price_ctiles(j) = 100*(nless+.5*nequal)/height(price_data_2);
     end
     estimation_data_2.price_ctile = [price_data_2.price_ctiles;price_data_2.price_ctiles];

    clear B_xm nless nequal j

    % Calculate percentile of winning bid in auction 1

    
    for i = 1:J
        bid = bid_1_data_2.bid_1(i);
        nless = sum(bid_1_data_2.bid_1<bid);
        nequal = sum(bid_1_data_2.bid_1==bid);
        bid_1_data_2.bid_ctiles(i) = 100*(nless+.5*nequal)/height(bid_1_data_2);
    end
    estimation_data_2.winning_bid_ctile = [bid_1_data_2.bid_ctiles(1:J);bid_1_data_2.bid_ctiles(1:J)];
    
    clear bid nless nequal i

    % Get bandwidths used in estimation of (8) and (9)

    estimation_data_2.h = g_bho_b2_p.bw;
    estimation_data_2.h_p = g_bho_b2_p.bw_x_2;

    % Get min and max prices in auction 1

	estimation_data_2.min_price = repelem(min(estimation_data_2.price),J*2,1);
    estimation_data_2.max_price = repelem(max(estimation_data_2.price),J*2,1);

    % Assign observations to price bins, B_x.

    estimation_data_2.p_trim = (estimation_data_2.price>=estimation_data_2.min_price+estimation_data_2.h_p ...
                                & estimation_data_2.price<=estimation_data_2.max_price-estimation_data_2.h_p);

    p_groups = linspace(min(estimation_data_2.price_ctile(estimation_data_2.p_trim==1)),...
                max(estimation_data_2.price_ctile(estimation_data_2.p_trim==1)),X_S+1);
    estimation_data_2.B_x = zeros(J*2,1);  
    for B_xm = 1:X_S
        estimation_data_2.B_x(estimation_data_2.price_ctile>=p_groups(B_xm) & estimation_data_2.price_ctile<p_groups(B_xm+1)) = B_xm;
    end
    clear p_groups
    bootstrap_data(boot_start:boot_end,1:16) = estimation_data_2;
 end
 
 clear estimation_data_2 boot_start boot_end B_xm boot bootstrap_draws

 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Comment: All the necessary variables are now defined, and from here on  %
%   the testing is performed. The prior steps performed are executed in   %
%   the GenerateData.m script in the Monte-Carlo simulation.              %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% 13. LR - test: calculate variance matrix using a blocked bootstrap method

    % Initiate vector to store means from each boostrap iteration
    means = zeros(BB_samples,length(B_xs_for_testing));

    for b = 1:BB_samples    
        
        % Extract all observations from bootstrap sample corresponding to
        % boot
        large_resample = bootstrap_data(bootstrap_data.boot==b,["pseudo_value","bid_2","B_x","winning_bid_ctile"]);

        % Extract bids from the large_sample belonging to the B_xs_for_testing
        BB_sample = large_resample(large_resample.B_x==B_xs_for_testing(1),:);
        for tbl = 2:length(B_xs_for_testing)
           tbl_temp = large_resample(large_resample.B_x==B_xs_for_testing(tbl),:);
           BB_sample = [BB_sample;tbl_temp];
        end

        % Calculate (b_m=\underline(b)_{1,1})\(\underline(b)_{m,1})
        min_win_bid_percentile = zeros(length(B_xs_for_testing),1);
        for B_xm = 1:length(B_xs_for_testing)   
            min_win_bid_percentile(B_xm) = min(BB_sample.winning_bid_ctile(BB_sample.B_x==B_xs_for_testing(B_xm)));    
        end
        b_m = zeros(length(B_xs_for_testing),1);
        for B_xm = 1:length(B_xs_for_testing)
           b_m(B_xm) =  100*min_win_bid_percentile(1)/min_win_bid_percentile(B_xm);
        end
        
        % Calculate G^{-1}_xm(b_m) (by price bin B_xm: the bid corresponding to  
        % b_m percentile of bids in bin B_xm).
        bid_h = zeros(length(B_xs_for_testing),1);
        for B_xm = 1:length(B_xs_for_testing)
           bid_h(B_xm) = prctile(BB_sample.bid_2(BB_sample.B_x==B_xs_for_testing(B_xm)),b_m(B_xm));       
        end

        % Get \overline{B}_xm
        B_xm_overline_sample = BB_sample(BB_sample.B_x==B_xs_for_testing(1) & BB_sample.bid_2<=bid_h(1),:);
        for tbl = 2:length(B_xs_for_testing)
           tbl_temp = BB_sample(BB_sample.B_x==B_xs_for_testing(tbl) & BB_sample.bid_2<=bid_h(tbl),:);
           B_xm_overline_sample = [B_xm_overline_sample;tbl_temp];
        end

        % Get \underline{B}_xm
        B_xm_overline_sample.q_l = zeros(height(B_xm_overline_sample),1);
        B_xm_overline_sample.q_h = zeros(height(B_xm_overline_sample),1);
        for B_xm = 1:length(B_xs_for_testing)        
            B_xm_overline_sample.q_l(B_xm_overline_sample.B_x==B_xs_for_testing(B_xm)) = ...
                            repelem(quantile(B_xm_overline_sample.bid_2(B_xm_overline_sample.B_x==B_xs_for_testing(B_xm)),tau/100),....
                                sum(B_xm_overline_sample.B_x==B_xs_for_testing(B_xm)),1);
            B_xm_overline_sample.q_h(B_xm_overline_sample.B_x==B_xs_for_testing(B_xm)) =...
                            repelem(quantile(B_xm_overline_sample.bid_2(B_xm_overline_sample.B_x==B_xs_for_testing(B_xm)),(100-tau)/100),....
                                sum(B_xm_overline_sample.B_x==B_xs_for_testing(B_xm)),1);  
        end
        
        % Calculate \hat{\mu}_mb for the bootstrap sample using equation (12) 
        for B_xm = 1:length(B_xs_for_testing)
           means(b,B_xm) = mean(B_xm_overline_sample.pseudo_value(B_xm_overline_sample.B_x==B_xs_for_testing(B_xm))); 
        end
    end

     % Calculate the bootstrap variance matrix used in the LR test
    variance_matrix = zeros(length(B_xs_for_testing),length(B_xs_for_testing));
    for B_xm = 1:length(B_xs_for_testing)
        variance_matrix(B_xm,B_xm) = var(means(:,B_xm));
    end
    
    clear BB_sample BB_sampling B_xm_overline_sample b_m bid_h large_resample B_xm b tbl min_win_bid_percentile
%% 14. Get \overline{B}_xm from estimation_data

    % Extract bids from the estimation_data belonging to the B_xs_for_testing
    B_x_sample = estimation_data(estimation_data.B_x==B_xs_for_testing(1),["pseudo_value","bid_2","B_x","winning_bid_ctile"]);
    for B_x = 2:length(B_xs_for_testing)
       tbl_temp = estimation_data(estimation_data.B_x==B_xs_for_testing(B_x),["pseudo_value","bid_2","B_x","winning_bid_ctile"]);
       B_x_sample = [B_x_sample;tbl_temp];
    end
    
    % Calculate (b_m=\underline(b)_{1,1})\(\underline(b)_{m,1})
    min_win_bid_percentile = zeros(length(B_xs_for_testing),1);
    for B_xm = 1:length(B_xs_for_testing)   
        min_win_bid_percentile(B_xm) = min(B_x_sample.winning_bid_ctile(B_x_sample.B_x==B_xs_for_testing(B_xm)));    
    end
    b_m = zeros(length(B_xs_for_testing),1);
    for B_xm = 1:length(B_xs_for_testing)
       b_m(B_xm) =  100*min_win_bid_percentile(1)/min_win_bid_percentile(B_xm);
    end

    % Calculate G^{-1}_xm(b_m) (by price bin B_xm: the bid corresponding to  
    % b_m percentile of bids in bin B_xm).
    bid_h = zeros(length(B_xs_for_testing),1);
    for B_xm = 1:length(B_xs_for_testing)
       bid_h(B_xm) = prctile(B_x_sample.bid_2(B_x_sample.B_x==B_xs_for_testing(B_xm)),b_m(B_xm));       
    end
    
   % Get \overline{B}_xm
    B_xm_overline_sample = B_x_sample(B_x_sample.B_x==B_xs_for_testing(1) & B_x_sample.bid_2<=bid_h(1),:);
    for tbl = 2:length(B_xs_for_testing)
       tbl_temp = B_x_sample(B_x_sample.B_x==B_xs_for_testing(tbl) & B_x_sample.bid_2<=bid_h(tbl),:);
       B_xm_overline_sample = [B_xm_overline_sample;tbl_temp];
    end
    
    clear B_x_sample B_xm b_m B_x bid_h min_win_bid_percentile tbl tbl_temp
%% 15. Calculate LR-test statistic and get p-value
    
    %\underline{B}_xm is calculated insde the BHHS_test_stat function
    % LR_test = [p_value, test_statistic]
    LR_test = BHHS_test_stat(B_xm_overline_sample,'pseudo_value','B_x','bid_2',tau/100,variance_matrix);

    disp(strcat("p-value = ",num2str(LR_test(1))," and test-statistic = ",num2str(LR_test(2))))
    
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Comment: The test is now complete. Steps 13 - 15 are executed in the    %
% LRTest.m script in the Monte-Carlo study.                               %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


    
