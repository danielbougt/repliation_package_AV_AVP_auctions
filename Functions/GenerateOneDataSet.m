function [bid_1_data,bid_2_data,price_data] = GenerateOneDataSet(APV,J)
%Generate bid function in auction 1

    x_is = [0:0.001:2]';
    
    
    %define number of observations = J*2
    no_observations = J*2;
    
    sequence_id = 1:J;
    bid_data = table(transpose(sequence_id));
    bid_data.Properties.VariableNames = "sequence_id";
    
    %Draw T_s
    bid_data.t = unifrnd(1,2,[J,1]);
    
    % Draw Y_i and generate X_i,s = T_sY_i
    bid_data.x_1 = bid_data.t.*unifrnd(0,1,[J,1]);
    bid_data.x_2 = bid_data.t.*unifrnd(0,1,[J,1]);
    bid_data.x_3 = bid_data.t.*unifrnd(0,1,[J,1]);
    
    %Find highest X_i,s
    bid_data.y_1 = max(table2array(bid_data(:,3:5)),[],2);
    
    %Find bidders in auction 2 and order bid_data
    bid_data.x_12 = min(table2array(bid_data(:,3:5)),[],2);
    bid_data.x_22 = min(maxk(table2array(bid_data(:,3:5)),2,2),[],2);    
    
    % Calculate bids in auction 1
    temp = table([bid_data.sequence_id;bid_data.sequence_id;bid_data.sequence_id;repelem(0,length(x_is))']);
    temp.Properties.VariableNames = "sequence_id";
    temp.x = [bid_data.y_1;bid_data.x_12;bid_data.x_22;x_is];
    temp.F_x_is = temp.x.^2/2.*(temp.x<=1)+(temp.x-1).*(temp.x>1)+temp.x.*((2-temp.x)./2).*(temp.x>1);
    temp.bidder = [1:length(temp.x)]';
    temp = sortrows(temp,"x");
    if APV == 0
         temp.b_2 = 2.*temp.x./3;
    else
        temp.b_2 = temp.x/2;
    end
    temp.bid_1 = cumtrapz(temp.F_x_is,temp.b_2);
    temp = sortrows(temp,"bidder");
    temp = temp(temp.sequence_id~=0,:);
    
    % Get bid 1 data
    bid_1_data = temp(:,[4,1,2,6]);
    
    % Get price 1 data
    price_data = bid_1_data(1:J,[2,4]);
    price_data.Properties.VariableNames = ["sequence_id","p_1"];
    
    % Get bid 2 data
    bid_2_data = bid_1_data(((J+1):3*J),1:3);
    bid_2_data.y_1 = [bid_1_data.x(1:J);bid_1_data.x(1:J)];
    if APV == 0
         bid_2_data.bid_2 = bid_2_data.x./3 + bid_2_data.y_1./3;
    else
        bid_2_data.bid_2 = bid_2_data.x/2;
    end
    
    bid_2_data = bid_2_data(:,[1,2,3,5]);
end