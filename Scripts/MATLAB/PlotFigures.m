%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Creators: Daniel Bougt, Gagan Ghosh, Heng Liu							  %
% Contact: daniel.bougt@gmail.com										  %
% Description of file: Run this code to plot CDFs of pseudo-valuations in %
%       different price bins, \undeline{B}_x (p_group). The code generates%
%       an average over the data-set generated in "simData.m" file, and   %
%       draws also generates a plot of a single simulation.               %
%       This file is used to generate figures (5) and (6) in Bougt et al. %
%       (2023).                                                           %
%																		  %
% Descripton of variables to set before running the code:				  %
%	APV: set this variable to 0 if you want to generate plots from the AV % 
%       model and, set it to 1 if you want to generate plots from the APV %
%       model. The 'APV' variable also defines 'model' variable.          %
%	J: the number of sequences in the input file used.					  %
%	no_sims: the number of bid-data-sets in the input file used           %
%	dir_path: the directory where AV and APV folders are located.         %
%	p_g_1: the price bin with lower prices - B_xl.						  %
%	p_g_2: the price bin with higher prices B_xh. p_g_1<p_g_2			  %
%   c_tile: tau - corresponds to the trimming used in the means test to   %
%       define \underline{B}_x.                                           %
%   bins: the number of evenly spaced bins to group pseudo-valuations in  %
%       when plotting the CDFs.                                           %
%																		  %
% File dependencies:                                                      %
%	1. 'dir_path'/LR/'model'/Data/'J'_'no_sims'.mat	    				  %
%	2. CondCDF.m (must be added to path)								  %
%																		  %
% Comment: before running this file with your set of (APV, J, no_sims) you%
%       you must run the dataGeneration.m file with the same set of       %
%       variables. (APV, J, no_sims) defines the data file loaded where   %
%       bids are stored.                                                  %
%																		  %
% Outputs: the following figures are saved in                             %
%   'dir_path'/'model'/Figures/                                           %
%	    1. B_xl_'p_g_1'_B_xh_'p_g_2'_J_'J'.pdf                            %
%	    2. B_xl_'p_g_1'_B_xj_'p_g_2'_J_'J'_sim_'sim_one_draw'.pdf         %
%																		  %
%																		  %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% 1.
clear all
%% 2. Set seed for reproducibility

rng(1234);

%% 3. Set up - change to your preferences

% Set project-directory
dir_path = "C:\Users\Daniel\Desktop\BougtetalReplicationPackage";

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% In the paper we use the following to generate the Figures 5 and 6:      %
%   APV = 0 - panel b of each figure                                      %
%   APV = 1 - panel a of each figure                                      %
%   J = 5000                                                              %
%   p_g_1 = 12; - figure 5                                                %
%   p_g_2 = 13; - figure 5                                                %
%   p_g_1 = 6; - figure 6                                                 %
%   p_g_2 = 12; - figure 6                                                %
%   c_tile = 20; - figure 5 and 6                                         %
%   bins = 20; - figure 5 and 6                                           %
%   no_sims = 100; - figure 5 and 6                                       %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

APV = 1;
J = 5000;
p_g_1 = 12;
p_g_2 = 13;
c_tile = 20;
bins = 20;
no_sims = 100; %this should be the same as in GenerateData.m

%% 4. Load data and set output file name

% Makes sure that output folder exsts and create otherwise
if APV == 0
	model = "AV";
	if not(isfolder(strcat(dir_path,'/Figure_1/',model)))
       mkdir(strcat(dir_path,'/Figure_1/',model));
    end
else
	model = "APV";
	if not(isfolder(strcat(dir_path,'/Figure_1/',model)))
       mkdir(strcat(dir_path,'/Figure_1/',model));
    end
end

% Load data
input_file_name = strcat(dir_path,'/LR/',model,'/Data/',num2str(J),'_',num2str(no_sims),'.mat');
data = load(input_file_name);
data = data.stored_results;

% Set output file name and figure title for "average CDFs with CIs"
output_file_name = strcat(dir_path,'/Figure_1/',model,'/B_xl_',num2str(p_g_1),'_B_xh_',num2str(p_g_2),'_J_',num2str(J),'.pdf');
fig_title = strcat(model,": p_1\leq p_2");

% Set output file name and figure title for "one simulation CDF"
sim_one_draw = randi(no_sims,1,1);
one_sim_output_file = strcat(dir_path,'/Figure_1/',model,'/B_xl_',num2str(p_g_1),'_B_xh_',num2str(p_g_2),'_J_',num2str(J),'_sim_',num2str(sim_one_draw),'.pdf');
one_sim_fig_title = strcat(model," - one simulation",": p_1\leq p_2");

%% 5. Generate plot of average CDF with CIs

% Extract data based on price bin variables: p_g_1, p_g_2
data_1 = data(data.p_group==p_g_1,:);
data_2 = data(data.p_group==p_g_2,:);

% Find the mean bounds on auction 1 prices in the two groups. These are 
% used in the plotting as p_i\in[mean_p_i_l,mean_p_i_h]

p_l_l = zeros(no_sims,1);
p_l_h = zeros(no_sims,1);

p_h_l = zeros(no_sims,1);
p_h_h =zeros(no_sims,1);

for sim = 1:no_sims    
    p_l_l(sim) = min(data_1.price_approx(data_1.simulation==sim));
    p_l_h(sim) = max(data_1.price_approx(data_1.simulation==sim));

    p_h_l(sim) = min(data_2.price_approx(data_2.simulation==sim));
    p_h_h(sim) = max(data_2.price_approx(data_2.simulation==sim));
end

mean_p_l_l = round(mean(p_l_l),2);
mean_p_l_h = round(mean(p_l_h),2);

mean_p_h_l = round(mean(p_h_l),2);
mean_p_h_h = round(mean(p_h_h),2);

% Estimate CDFs for each data-set

CDFS = zeros(1,4); % cannot preallocate size because the number of elements in each \underline{B}_xi is unknown (and different) for each sim
for i=1:no_sims
    
    % extract data
    sim = i;    
    data_l = data_1(data_1.simulation==sim,:);
    data_h = data_2(data_2.simulation==sim,:);
    
    % Find \underline{p}_m
    perc_p_1 = min(data_l.winner_ctile);
    perc_p_2 = min(data_h.winner_ctile);
    
    % Extract \overline{B}_xh
    p_2_co = 100*perc_p_1/perc_p_2;
    bid_h = prctile(data_h.bid,p_2_co);
    data_h = data_h(data_h.bid<=bid_h,:);
    
    % Extract \underline{B}_xi with tau = c_tile
    min_b_l = prctile(data_l.bid,c_tile);
    max_b_l = prctile(data_l.bid,(100-c_tile));
    min_b_h = prctile(data_h.bid,c_tile);
    max_b_h = prctile(data_h.bid,(100-c_tile));
    data_l = data_l(data_l.bid>=min_b_l & data_l.bid<=max_b_l,:);
    data_h = data_h(data_h.bid>=min_b_h & data_h.bid<=max_b_h,:);
    x_l = data_l.pseudo_x;
    x_h = data_h.pseudo_x;
    
    % Calculate conditional CDFs of pseudo-valuations for each bin
    CDFS_temp = CondCDF(x_l,x_h);    
    CDFS_temp = [CDFS_temp,repelem(sim,length(CDFS_temp),1)];    
    CDFS = [CDFS;CDFS_temp];
    
end

% Get means, 2.5 quantile, and 97.5 quantile of estimated CDFs for each bin.

CDFS = CDFS(2:end,:); % remove first zero entry from initialization

% Get evenly spaced bin-intervals
min_x = min(CDFS(:,1));
max_x = max(CDFS(:,1));
x_space = linspace(min_x-0.0001,max_x,bins);%linspace(min_x-.0001,max_x,bins);
if max_x < x_space(bins)
    x_space = [x_space,max_x];
else
    x_space = [x_space,max_x+0.0001];
end

% Allocate each entry in CDFs to a bin
CDFS = [CDFS,zeros(length(CDFS),1)];
CDFS = table(CDFS(:,1),CDFS(:,2),CDFS(:,3),CDFS(:,4),CDFS(:,5));
CDFS.Properties.VariableNames =["x","X1","X2","sim","bin"];
for bin = 1:bins
    CDFS.bin(x_space(bin)<=CDFS.x & CDFS.x<=x_space(bin+1)) = bin;
end

% initilize arrrays used for plot

% \underline{B}_xl 
bin = [1:bins]';
plot_matrix_1 = table(bin);
plot_matrix_1.x_mean = zeros(bins,1);
plot_matrix_1.F1_mean = zeros(bins,1);
plot_matrix_1.CI_L = zeros(bins,1);
plot_matrix_1.CI_U = zeros(bins,1);

% \underline{B}_xh 
plot_matrix_2 = table(bin);
plot_matrix_2.x_mean = zeros(bins,1);
plot_matrix_2.F2_mean = zeros(bins,1);
plot_matrix_2.CI_L = zeros(bins,1);
plot_matrix_2.CI_U = zeros(bins,1);

% populate arrays used for plot
for bin = 1:bins
    
    plot_matrix_1.x_mean(bin) = mean(CDFS.x(CDFS.bin==bin));
    plot_matrix_1.F1_mean(bin) = mean(CDFS.X1(CDFS.bin==bin));
    plot_matrix_1.CI_L(bin) = prctile(CDFS.X1(CDFS.bin==bin),2.5);
    plot_matrix_1.CI_U(bin) = prctile(CDFS.X1(CDFS.bin==bin),97.5);
    
    plot_matrix_2.x_mean(bin) = mean(CDFS.x(CDFS.bin==bin));
    plot_matrix_2.F2_mean(bin) = mean(CDFS.X2(CDFS.bin==bin));
    plot_matrix_2.CI_L(bin) = prctile(CDFS.X2(CDFS.bin==bin),2.5);
    plot_matrix_2.CI_U(bin) = prctile(CDFS.X2(CDFS.bin==bin),97.5);
    
end

% Plot for output
min_x = round(min_x,2);
max_x = round(max_x,2);

plotObj = plot(plot_matrix_1.x_mean,plot_matrix_1.F1_mean,....
plot_matrix_1.x_mean,plot_matrix_1.CI_U,....
plot_matrix_1.x_mean,plot_matrix_1.CI_L,....
plot_matrix_2.x_mean,plot_matrix_2.F2_mean,....
plot_matrix_2.x_mean,plot_matrix_2.CI_U,....
plot_matrix_2.x_mean,plot_matrix_2.CI_L);

xlabel('Valuation');
ylim([0 1]);
xlim([min_x max_x])
set(plotObj,{'LineStyle'},{'-',':',':','-',':',':'}');
set(plotObj,{'LineWidth'},{2;2;2;2;2;2});
set(plotObj,{'Color'},{'r','r','r','b','b','b'}');
set(plotObj([3,6]),{'HandleVisibility'},{'off'}');
leg1=legend(strcat('$\hat{F_1}(v|p_1\in[',num2str(mean_p_l_l),',',num2str(mean_p_l_h),'])$'),....
    '95\% CI $\hat{F_1}(v|\cdot)$',....
    strcat('$\hat{F_2}(v|p_2\in[',num2str(mean_p_h_l),',',num2str(mean_p_h_h),'])$'),....
    '95\% CI $\hat{F_2}(v|\cdot)$');
set(leg1,'Interpreter','latex','Location', 'southeast','NumColumns',1);
fig=gcf;
set(fig,'Name',fig_title);
fig.PaperPositionMode = 'auto';
fig_pos = fig.PaperPosition;
fig.PaperSize = [fig_pos(3) fig_pos(4)];
saveas(fig,output_file_name)


    
%% 6. Generate plot of CDF from one simulation

data_l = data_1(data_1.simulation==sim_one_draw,:);
data_h = data_2(data_2.simulation==sim_one_draw,:);

perc_p_1 = min(data_l.winner_ctile);
perc_p_2 = min(data_h.winner_ctile);

p_2_co = 100*perc_p_1/perc_p_2;
bid_h = prctile(data_h.bid,p_2_co);
data_h = data_h(data_h.bid<=bid_h,:);

min_b_l = prctile(data_l.bid,c_tile);
max_b_l = prctile(data_l.bid,(100-c_tile));

min_b_h = prctile(data_h.bid,c_tile);
max_b_h = prctile(data_h.bid,(100-c_tile));

data_l = data_l(data_l.bid>=min_b_l & data_l.bid<=max_b_l,:);
data_h = data_h(data_h.bid>=min_b_h & data_h.bid<=max_b_h,:);

x_l = data_l.pseudo_x;
x_h = data_h.pseudo_x;


CDFS_temp = CondCDF(x_l,x_h);    

one_sim_plot = plot(CDFS_temp(:,1),CDFS_temp(:,2),CDFS_temp(:,1),CDFS_temp(:,3));
ylim([0 1]);
xlim([min_x max_x])
set(one_sim_plot,{'LineStyle'},{'-','-'}');
set(one_sim_plot,{'LineWidth'},{2;2});
set(one_sim_plot,{'Color'},{'r','b'}');
fig=gcf;
set(fig,'Name',one_sim_fig_title);
fig.PaperPositionMode = 'auto';
fig_pos = fig.PaperPosition;
fig.PaperSize = [fig_pos(3) fig_pos(4)];
saveas(fig,one_sim_output_file)

