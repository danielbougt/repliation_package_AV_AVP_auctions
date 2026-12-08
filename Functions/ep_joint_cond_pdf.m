%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Creators: Daniel Bougt, Gagan Ghosh, Heng Liu							  %
% Contact: bougtdaniel@gmail.com										  %
% Description of file: function to estimate equation (9), using           %
%       epanechnikov kernel and rule of thumb bandwidth.                  %
%       Estimator of f(y|x_1=y,x_2)f(x_1=y,x_2)                           %   
%																		  %
% File dependencies: the following functions must be added to your path   %
%	1.ep_kernel.m			        									  %
%																		  %
% Function input: 3-column data array (or table).                         %
%   variable_1: y                                                         %
%   variable_2: x_1                                                       %
%   variable_3: x_2                                                       %
%																		  %
% Function output: 5-column data table.                                   %
%   x_2: values of x_2                                                    %
%   y: values of y                                                        %
%   f_x_x_cond: estimate of f(y|x_1=y,x_2)f(x_1=y,x_2)                    %
%   bw: bandwidth for x_1 and y                                           %
%   bw_x_2: bandwidth for x_2                                             %
%																		  %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function output=ep_joint_cond_pdf(data)
    if istable(data)==1
       data=table2array(data); 
    end
    
    % Set parameters
    c = 2.12;
    sd_x = std(data(:,1));
    obs = length(data(:,1));
    h = c*sd_x*(obs)^(-1/7);
    sd_cond = std(data(1:(obs/2),3));
    h_cond = c*sd_cond*(obs/2)^(-1/7);
    
    ep_joint_pdf = zeros(obs,1);

    for i=1:obs
       u_y = (data(i,1) - data(:,1))/h;
       u_x_1 = (data(i,1) - data(:,2))/h;
       u_x_2 = (data(i,3) - data(:,3))/h_cond;
       ku_y = ep_kernel(u_y);
       ku_x_1 = ep_kernel(u_x_1);
       ku_x_2 = ep_kernel(u_x_2);
       numerator=ku_y.*ku_x_1.*ku_x_2;
       ep_joint_pdf(i)=sum(numerator)/(h^2*h_cond*obs);
    end
    
    output=table(data(:,3));
    output.Properties.VariableNames="x_2";
    output.y = data(:,1);
    output.f_x_x_cond=ep_joint_pdf;
    output.bw=repelem(h,obs)'; 
    output.bw_x_2 = repelem(h_cond,obs)';
end
