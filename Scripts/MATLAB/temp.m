sim = 55;
pol = 20;

y_data = data.pseudo_v(data.simulation==sim & data.trim==1);
x_data = data.x_i(data.simulation==sim & data.trim==1);
x_data = array2table(x_data);
x_data.Properties.VariableNames = "x_i";
%x_data.constant = repelem(1,length(y_data),1);
x_data.p = data.p_1_approx(data.simulation==sim & data.trim==1);
%x_data = x_data(:,[2,1,3]);
x_data.x_i_p = x_data.x_i.*x_data.p;
varnames = x_data.Properties.VariableNames;
for polynomial = 2:pol
    name = strcat('x_i_',num2str(polynomial));
    name_2 = strcat('x_i_',num2str(polynomial),'_p');
    x_data.x_poly_p = x_data.x_i.^polynomial.*x_data.p;
    x_data.x_poly = x_data.x_i.^polynomial;
    varnames{length(varnames)+1} = name_2;
    varnames{length(varnames)+1} = name;    
    x_data.Properties.VariableNames = varnames;
end
%x_data_2 = x_data(:,[1,3,2,6:2:2*(polynomial+1)]);
x_data_2 = x_data(:,[2,1,5:2:2*(polynomial+1)]);
%x_data = x_data(:,[1,3:4,5:2:2*(polynomial+1),2,6:2:2*(polynomial+1)]);
x_data = x_data(:,[2:3,4:2:2*(polynomial),1,5:2:2*(polynomial+1)]);

x_matrix = table2array(x_data);
[b,bint,r,rint,stats] = regress(y_data,x_matrix);
x_matrix_2 = table2array(x_data_2);
[b_2,bint_2,r_2,rint_2,stats_2] = regress(y_data,x_matrix_2);


%[b_2(2), bint_2(2,:)]
[b_2(1), bint_2(1,:)]

x_true = data.x_true(data.simulation==sim & data.trim==1);

x_data_3 = x_data_2(:,3:(2+polynomial));

x_matrix_3 = table2array(x_data_3);

b_x = regress(x_true, x_matrix_3);

x_true =[x_true,x_matrix_3*b_x, x_data.x_i];

x_true = sortrows(x_true,1);

hold on
plot(x_true(:,1),x_true(:,2),'r')
plot(x_true(:,1),x_true(:,1),'b')
hold off
hold on
plot(x_true(:,1),x_true(:,3),'r')
plot(x_true(:,2),x_true(:,3),'b')
