%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Creators: Daniel Bougt, Gagan Ghosh, Heng Liu							  %
% Contact: bougtdaniel@gmail.com										  %
% Description of file: function to calculate the test statistic and       %
%       p-value of the LR in Bartholomew (1959) and Haile et al. (2003)   %
%       using block bootstrapped variance matrix.                         %
%																		  %
% File dependencies: the following functions must be added to your path   %
%	1.ep_kernel.m			        									  %
%																		  %
% Function inputs:                               .                        %
%   data: table with data.                                                %
%   x: string with the variable name in data for which the test should be %
%       applied to. 'pseudo_x' in Bougt et al. (2023)                     %
%   cat_variable: string with variable name in data that defines the      %
%       categories for which the difference in means should be tested.    %
%       'p_group' (price bin) in Bougt et al. (2023).                     %
%   trim_variable: string with variable name in data for which the bottom %
%       and top tau precent should be removed. 'bid' in Bougt et al.      %
%       (2023).                                                           %
%   tau: trims the observations such that top and bottom tau percent of   %
%       the x variable are removed in each cat_variable group.            %
%       tau = 20/100 in Bougt et al. (2023).                              %
%   variance_matrix: a unique(cat_variable)Xuniqe(cat_variable) diagonal  %
%       matrix with the variance where each element is the variance of x  %
%       by cat_variable. var_matrix is calculated using a block bootstrap %
%       procedure in the file " " in Bougt et al. (2023).                 %
%																		  %
% Function output: 2X1 vector                                             %
%   [1,1]: p_value_block - the p-value from LR-test.                      %
%   [1,2]: test_stat_block - test statistic for LR-test                   %
%																		  %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


function BHHS_test_stat = BHHS_test_stat(data,x,cat_variable,trim_variable,tau,variance_matrix);
    
    % Get the number of categories (price bins \underline{B}_xm to be
    % tested).
    categories = unique(data.(cat_variable));
    num_categories = length(categories);
   
    % Get \underline{B}t_xm
    data_1 = data;
    data_1.q_l = zeros(height(data_1),1);
    data_1.q_h = zeros(height(data_1),1);
    for cat = 1:num_categories        
        data_1.q_l(data_1.(cat_variable)==categories(cat)) = repelem(quantile(data_1.(trim_variable)(data_1.(cat_variable)==categories(cat)),tau),....
                                                                sum(data_1.(cat_variable)==categories(cat)),1);
        data_1.q_h(data_1.(cat_variable)==categories(cat)) = repelem(quantile(data_1.(trim_variable)(data_1.(cat_variable)==categories(cat)),1-tau),....
                                                                sum(data_1.(cat_variable)==categories(cat)),1);    
    end
    data_1 = data_1(data_1.(trim_variable)>=data_1.q_l & data_1.(trim_variable)<=data_1.q_h,:);
    
    % Get means - equation (12)
    means = zeros(num_categories,1);
    for cat = 1:num_categories
        means(cat) = mean(data_1.(x)(data_1.(cat_variable) == categories(cat)));
    end
   
    % Get a_n-matrix from the (block) bootstrapped variance matrix (n here
    % refers to the price-bins, i.e. the categorical variable).
    variance_block = variance_matrix;
    an_block = zeros(num_categories,1);
    for cat = 1:num_categories
       an_block(cat)= 1./variance_block(cat,cat);
    end
    
    % Get \mu_bar
    u_bar_block = sum(an_block.*means)/sum(an_block);
    
    % Find \mu_{xm,tau}^star from each category - equation (15) Haile et al. (2003)
    u_star_block = lsqisotonic(categories,means,an_block);
    
    % Find weights - w(k,\hat{\sigma}_bootstrap - corrollary 2 Haile et al. (2003)
    count_vector_block = zeros(1000,1);
    for sim = 1:1000        
        x_sim = mvnrnd(zeros(1,num_categories),variance_block,1);
        x_star = lsqisotonic(categories,x_sim,an_block);
        count_vector_block(sim) = length(unique(x_star));
    end
    weights_block = zeros(num_categories,1);
    for cat = 1:num_categories       
        weights_block(cat) = sum(count_vector_block==cat);
    end
    weights_block = weights_block./1000;
    
    % Calculate test-statistic 
    % = \sum_{cat_variable} a_n(\mu_{xm,tau}^star-\mu_bar)^2
    test_stat_block =sum(an_block.*(u_star_block-u_bar_block).^2);
    
    % Caluclate p-value - corrollary 2 Haile et al. (2003)
    p_value_block = 0;
    for cat = 2:num_categories
        p_value_block= p_value_block + weights_block(cat)*(1-chi2cdf(test_stat_block,cat-1));
    end 
    
    % Output
    BHHS_test_stat = [p_value_block,test_stat_block];
end
