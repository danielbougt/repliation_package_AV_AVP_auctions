%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Creators: Daniel Bougt, Gagan Ghosh, Heng Liu							  %
% Contact: bougtdaniel@gmail.com										  %
% Description of file: Run this code to create one data-set that contains %
%   'no_sims' bid-data sets and associated variables. Each data-set       %
%   contains data from 'J' sequences of auctions. The data-set that is    %
%   created and saved is used as inputs in files "LRTest.m" and           %
%   "PlotFigures.m". Each row is a bidder in the last auction of a        %
%   sequence "auction_id" in simulation "s. The data is generated using   %
%   the example in section 5.1 of the paper:                              %
%   X_is = T_sY_i                                                         %
%   T_s ~ U[1,2]                                                          %
%   Y_1 ~ U[0,1]                                                          %
%   APV: V(X_is,x_-is) = X_is                                             %
%   AV: V(X_is,x_-is) = (X_1s+ X_2s + X_3s)/3                             %
%																		  %
% Descripton of variables to set before running the code:				  %
%	APV: set this variable to 0 if you want to generate data-sets from the% 
%           AV model and set it to 1 if you want to generate datasets from%
%           the APV model.                                                %
%	J: decides the number of sequences that each data-set should be based %
%           upon. 														  %
%	no_sims: number of data-sets that you want to create (no of           %
%           Monte-carlo simulations). The files " " and " " will draw     %
%           data-sets from here.	                                      %
%	X_S: sets X(S) that is uesd to define the price bins B_x.             %
%	output_path: the directory where the output will be saved.            %
%																		  %
% File dependencies: the following functions must be added to your path   %
%	1. ep_joint_cond_pdf.m												  %
%	2. ep_joint_cond_cdf.m												  %
%																		  %
% Outputs: the following file with matlab data is saved                   %
%	output_path/model/J_no_sims.mat										  %
%																		  %
% Variables in the data-set created:									  %
%	auction_id: auction j in simulation									  %
%	bid: bid placed by the bidder in the last auction					  %
%	x: the signal received by the bidder								  %
%	pseudo_x: the reconstructed pseudo valuation using equation (6)		  %
%	price_approx: the price in auction j, small error occurs because of an%
%           approximation of the bid placed in auction 1 by the bidder    %
%           with the highest signal in a sequence j.        			  %
%	y_approx: approximation of the signal received based on price_approx  %
%	g: g_hat(bid,bid,price_approx) (equation (9))						  %
%	G: G_hat(bid,bid,price_approx) (equation (10))						  %
%	price_ctile: the percentile of price approx among the J sequences     %
%           F_p(price_approx) = 1/J*\sum_1^J 1(p_j<=price_approx).		  %
%				This variable is used to put bidders in price bins B_x.	  %
%	winner_ctile: the percentile of the signal of the winner in auction 1 %
%           G_{b_1_win} = 1/(N_2+1)\sum_j^(N_2+1)\sum_j=1^J1(b_1<=b_1_win)%
%			In the simulation we use the actual signal realizations to    %
%           calculate this to avoid having to find the bids of each bidder%
%			in auction 1, which is computationally burdensome. This is    %
%           however equivalent to having data on all the bids in auction 1%
%			since bidding strategies are monotone.						  %
%	bw_gid: h_b from equation (8) and (9).								  %
%	bw_p: h_p from equation (8) and (9).								  %
%	p_trim: 1 if [min_p+h_p<=price_approx<=max_p-h_p]                     %
%	p_group: The price bin of the pseudo-valuation - B_x.				  %
%	simulation: identifier for the data set - 1:no_sims.				  %
%																		  %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 1.

clear all

%% 2. Set seed for reproducibility

rng(1234)

%% 3. Set up simulation - change to your preferences

% Set project-directory
dir_path = "C:\Users\Daniel\Desktop\BougtetalReplicationPackage";

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% To replicate the figures and tables in the paper you must run this      %
%   script four times with the following settings:                        %
%   1.                                                                    % 
%       APV = 0;                                                          %
%       J = 5000;                                                         %
%       no_sims = 100;                                                    %
%       X_S = 25;                                                         %
%   2.                                                                    % 
%       APV = 1;                                                          %
%       J = 5000;                                                         %
%       no_sims = 100;                                                    %
%       X_S = 25;                                                         %
%   3.                                                                    % 
%       APV = 0;                                                          %
%       J = 2000;                                                         %
%       no_sims = 100;                                                    %
%       X_S = 10;                                                         %
%   4.                                                                    % 
%       APV = 1;                                                          %
%       J = 2000;                                                         %
%       no_sims = 100;                                                    %
%       X_S = 10;                                                         %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%Set variables for simulation
APV = 0;
J = 2000;
no_sims = 100;
X_S = 25;
bootstrap_samples = 100;

%% 4. Generate filepath for saving data

%Create filename for output file
if APV == 0
	model = "AV";
	if not(isfolder(strcat(dir_path,'/RT/',model,'/Data')))
       mkdir(strcat(dir_path,'/RT/',model,'/Data'));
    end
    if not(isfolder(strcat(dir_path,'/RT/',model,'/Data/Bootstrap/',num2str(J),'_',num2str(no_sims))))
       mkdir(strcat(dir_path,'/RT/',model,'/Data/Bootstrap/',num2str(J),'_',num2str(no_sims)));
    end
    if not(isfolder(strcat(dir_path,'/RT/',model,'/Tests')))
       mkdir(strcat(dir_path,'/RT/',model,'/Tests'));
    end
else
	model = "APV";
	if not(isfolder(strcat(dir_path,'/RT/',model,'/Data')))
       mkdir(strcat(dir_path,'/RT/',model,'/Data'));
    end
    if not(isfolder(strcat(dir_path,'/RT/',model,'/Data/Bootstrap/',num2str(J),'_',num2str(no_sims))))
       mkdir(strcat(dir_path,'/RT/',model,'/Data/Bootstrap/',num2str(J),'_',num2str(no_sims)));
    end
    if not(isfolder(strcat(dir_path,'/RT/',model,'/Tests')))
       mkdir(strcat(dir_path,'/RT/',model,'/Tests'));
    end
end

output_file_name = strcat(dir_path,'/RT/',model,'/Data/',num2str(J),'_',num2str(no_sims),'.mat');
csv_file_name = strcat(dir_path,'/RT/',model,'/Data/',num2str(J),'_',num2str(no_sims),'.csv');


%% 5. Set variables used in each simulation

%Generate bid function in auction 1
x_is = [0:0.001:2]';
F_x_is = x_is.^2/2.*(x_is<=1)+(x_is-1).*(x_is>1)+x_is.*((2-x_is)./2).*(x_is>1);
if APV ==1
    b_2 = x_is/2;
else
    b_2 = 2.*x_is./3;
end
p_z = cumtrapz(F_x_is,b_2);

%define number of observations = J*2
no_observations = J*2;

%% Simulation to generate bid data sets

%Pre-allocate memory for data to be printed to file
stored_results = zeros(no_observations*no_sims,15);
stored_results = array2table(stored_results);
stored_results.Properties.VariableNames = ["bid","x","pseudo_x","price_approx","y_approx","g","G","price_ctile","winner_ctile","bw_bid","bw_p","p_trim","p_group","auction_id","simulation"];
stored_results_2 = zeros(J*no_sims, 10);
stored_results_2 = array2table(stored_results_2);
stored_results_2.Properties.VariableNames = ["auction_id", "x_true", "b_1_approx", "G_1_b_1", "x_i", "p_1_approx", "y_1", "pseudo_v","trim","simulation"];

%Simulation starts here
for sim = 1:no_sims
    bootstrap_file_name = strcat(dir_path,'/RT/',model,'/Data/Bootstrap/',num2str(J),'_',num2str(no_sims),'/',num2str(sim),'.csv');
    bootstrap_data = zeros(J*(bootstrap_samples+1), 6);   
    bootstrap_data = array2table(bootstrap_data);
    bootstrap_data.Properties.VariableNames =["auction_id","pseudo_v", "x_i","p_1_approx", "trim", "boot"];
    row_start = 1+(sim-1)*no_observations;
    row_end = sim*no_observations;
    row_start_2 = 1+(sim-1)*J;
    row_end_2 = sim*J;
    stored_results.simulation(row_start:row_end) = repelem(sim,no_observations,1);
    stored_results_2.simulation(row_start_2:row_end_2) = repelem(sim,J,1);


    auction_id = 1:J;
    bid_data = table(transpose(auction_id));
    bid_data.Properties.VariableNames = "auction_id";
    
	%Draw T_s
	bid_data.t = 1+(2-1)*rand(J,1);
	
	% Draw Y_i and generate X_i,s = T_sY_i
    bid_data.x_1 = bid_data.t.*rand(J,1);
    bid_data.x_2 = bid_data.t.*rand(J,1);
    bid_data.x_3 = bid_data.t.*rand(J,1);
	
	%Find highest X_i,s and calculate y_approx and price_approx from p_z vector
    bid_data.y_1 = max(table2array(bid_data(:,3:5)),[],2);
    bid_data.y_approx_pos = arrayfun(@(x) find(min(abs(x-x_is))==abs(x-x_is)),bid_data.y_1);
    bid_data.y_approx = x_is(bid_data.y_approx_pos);
    bid_data.p_1_approx = p_z(bid_data.y_approx_pos);

    
	%Find bidders in auction 2 and order bid_data
	bid_data.x_12 = min(table2array(bid_data(:,3:5)),[],2);
    bid_data.x_22 = min(maxk(table2array(bid_data(:,3:5)),2,2),[],2);
    bid_data = bid_data(:,[1,2,6:11]);
    
	%Calculate bid in auction 2
    if APV == 1
        bid_data.bid_1 = bid_data.x_12./2;
        bid_data.bid_2 = bid_data.x_22./2;
    else
        bid_data.bid_1 = bid_data.x_12./3 + bid_data.y_1./3;
        bid_data.bid_2 = bid_data.x_22./3 + bid_data.y_1./3;
    end
    

    for boot = 0:bootstrap_samples
        boot_start = boot*J+1;
        boot_end = (boot+1)*J;
        bootstrap_data.boot(boot_start:boot_end) = repelem(boot,J,1);
        if boot == 0
            sample_selection = transpose(auction_id);
        else
            sample_selection = randi(J,J,1);
        end
        % Calculate G_1(b_1^{N:N} i.e. the cdf of the winning bid in auction 1
        G_1 = bid_data.p_1_approx(sample_selection);
        G_1 = sortrows(G_1,1);
        G_1 = table(G_1);
        G_1.dist = transpose(auction_id)./J;
        win_1 = G_1.G_1;
    
        bid_data_2 = table(bid_data.auction_id(sample_selection));
        bid_data_2.Properties.VariableNames = "auction_id";
        bid_data_2.x_22 = bid_data.x_22(sample_selection);
        bid_data_2.x_22_pos = arrayfun(@(x) find(min(abs(x-x_is))==abs(x-x_is)), bid_data_2.x_22);
        bid_data_2.b_1_22_approx = p_z(bid_data_2.x_22_pos);
        bid_data_2.G_1_pos = arrayfun(@(x) min(find(min(abs(x-win_1))==abs(x-win_1))),bid_data_2.b_1_22_approx);
        bid_data_2.G_1_b_1 = G_1.G_1(bid_data_2.G_1_pos);
        bid_data_2.x_i = G_1.dist(bid_data_2.G_1_pos);
        bid_data_2.p_1_approx = bid_data.p_1_approx(sample_selection); 
        bid_data_2.y_1 = bid_data.y_1(sample_selection);
    
	    % Collect bids for estimation
        bids = [bid_data.bid_1(sample_selection);bid_data.bid_2(sample_selection)];
        highest_other_bid = [bid_data.bid_2(sample_selection);bid_data.bid_1(sample_selection)];
        price_data = [bid_data.p_1_approx(sample_selection);bid_data.p_1_approx(sample_selection)];
        biddata = table(bids,highest_other_bid,price_data);
    
        % Estimate bid distributions - equations (8) and (9)
        bid_joint_pdf = ep_joint_cond_pdf(biddata);
        bid_joint_cdf = ep_joint_cond_cdf(biddata);
        
	    %Gather data that will be sent to output file
        pseudo = table([bid_data.x_12(sample_selection);bid_data.x_22(sample_selection)]);
        pseudo.Properties.VariableNames = "x";
        pseudo.bid = bids;
        pseudo.ho_bid = highest_other_bid;
        pseudo.price_approx = price_data;
        pseudo.y_approx = [bid_data.y_approx(sample_selection);bid_data.y_approx(sample_selection)];
        pseudo.g = bid_joint_pdf.f_x_x_cond;
        pseudo.G = bid_joint_cdf.F_x_x_cond;
        
	    %Calculate pseudo-values
	    pseudo.pseudo_x = pseudo.bid+pseudo.G./pseudo.g;
        
	    %Calculate percentile of price in auction 1 
        price_ctiles = zeros(J,1);
        price_data = price_data(1:J);
        for j = 1:J
            p = price_data(j);
            nless = sum(price_data<p);
            nequal = sum(price_data==p);
            price_ctiles(j) = 100*(nless+.5*nequal)/length(price_data);
        end
        pseudo.price_ctile = [price_ctiles;price_ctiles];
        
	    %Calculate the percentile of the winning bid of the winner in auction 1
        winner_ctile = zeros(J,1);    
        y_1 = bid_data.y_1(sample_selection);    
        x_data = [bid_data.y_1(sample_selection); bid_data.x_12(sample_selection); bid_data.x_22(sample_selection)];
        for j =1:J
            y = y_1(j);
            nless = sum(x_data<y);
            nequal = sum(x_data==y);
            winner_ctile(j) = 100*(nless+.5*nequal)/length(x_data);
        end
        pseudo.winner_ctile = [winner_ctile;winner_ctile];
        
	    %Get bandwidth parameters from estimations
	    pseudo.bw = bid_joint_pdf.bw;
        pseudo.bw_p = bid_joint_pdf.bw_x_2;    
        
	    %Get min and max price and min and max bids
	    pseudo.min_p = repelem(min(pseudo.price_approx),J*2,1);
        pseudo.max_p = repelem(max(pseudo.price_approx),J*2,1);
        pseudo.min_b = repelem(min(pseudo.bid),J*2,1);
        pseudo.max_b = repelem(max(pseudo.bid),J*2,1);
        
	    %Generate trim variable
        pseudo.p_trim = (pseudo.price_approx>=pseudo.min_p+pseudo.bw_p & pseudo.price_approx<=pseudo.max_p-pseudo.bw_p);
        pseudo.b_trim = (pseudo.bid>=pseudo.min_b+pseudo.bw & pseudo.bid<=pseudo.max_b-pseudo.bw);
        pseudo.trim = pseudo.p_trim.* pseudo.b_trim;
        
	    %Populate price bins: p_group = B_x
        no_p_groups = X_S;
        p_groups = linspace(min(pseudo.price_ctile(pseudo.p_trim==1)),max(pseudo.price_ctile(pseudo.p_trim==1)),no_p_groups+1);
        pseudo.p_group = zeros(J*2,1);
        for p = 1:no_p_groups
            pseudo.p_group(pseudo.price_ctile>=p_groups(p) & pseudo.price_ctile<p_groups(p+1)) = p;
        end
        
        pseudo.auction_id = [bid_data.auction_id(sample_selection);bid_data.auction_id(sample_selection)];
        bid_data_2.pseudo_v = pseudo.pseudo_x((J+1:2*J));
        bid_data_2.trim = pseudo.trim((J+1:2*J));
        
        if boot == 0
            stored_results(row_start:row_end,1:14) =  pseudo(:, [2,1,8,4:7,9:12,17,20:21]);
            stored_results_2(row_start_2:row_end_2,1:9) = bid_data_2(:,[1:2,4,6:11]);
        end
        bootstrap_data(boot_start:boot_end,1:5) = bid_data_2(:,["auction_id", "pseudo_v", "x_i","p_1_approx", "trim" ]);
    end
    writematrix(table2array(bootstrap_data),bootstrap_file_name);
end

%% 6. Print data to file
stored_results_2.pseudo_v = round(stored_results_2.pseudo_v,5);
save(output_file_name,'stored_results_2');
writematrix(table2array(stored_results_2),csv_file_name);
