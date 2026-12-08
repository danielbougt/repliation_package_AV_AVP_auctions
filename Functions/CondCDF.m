%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Creator: Daniel Bougt, Gagano Ghosh, Heng Liu							  %
% Contact: bougtdaniel@gmail.com										  %
% Description of file: Function to get the empirical CDFs of r.v. x1 and  %
%       x2 over the range supp(x1)Usupp(x2). The width of each interval   %
%       is 0.005.                                                         %
%																		  %
% Function input: two numerical vectors x1 and x2.                        %
%																		  %
% Function output: 3-column array.                                        %
%   z: the upper bound of an interval.                                    %
%   x1_cdf: empirical cdf of F_x1(z).                                     %
%   x2_cdf: empirical cdf of F_x2(z).                                     %
%																		  %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

function CondCDF = CondCDF(x1,x2)
    
    % Get observations of each r.v.
    n = length(x1);
    m = length(x2);
    
    % get support of each r.v.
    x1min = min(x1);
    x1max = max(x1);
    x2min = min(x2);
    x2max = max(x2);
    
    % get supp(x1)Usupp(x2)
    min_x = min([x1min,x2min])-0.00001;
    max_x = max([x1max,x2max])+.00001;
    points = round((max_x-min_x)/.005);
    z = linspace(min_x,max_x,points);
    if max_x<z(points)
        z = [z,max_x];
    end
    z = z';
    
    points = length(z);
    
    % initizialize CDFs
    x1_cdf = zeros(points,1);
    x2_cdf = zeros(points,1);
    
    % calculate CDFs
    for i=1:points
       x1_cdf(i) = sum(x1<=z(i))/n;
       x2_cdf(i) = sum(x2<=z(i))/m;        
    end
    
    % Output
    CondCDF = [z,x1_cdf, x2_cdf];

end
