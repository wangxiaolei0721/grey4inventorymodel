% clear data and figure
clc;
clear;
close all;
%% model setting
% equation parameter
lambda=0.08;
demand=50;
% produce simulated trajectory
rng(4); % 1 2 5
% the order quantity
Q_vector=360+randi([0,120],10,1);
% the time of order arrival
t0=0;
% the time resolution
delta_t=1;
% order cycles
m=length(Q_vector);
%% initialization of data storage
time_true = {};
time_true_t0 = {};
level_diff_true = {};
level_true = {};
time_simu = {};
time_simu_t0 = {};
level_diff_simu = {};
level_simu = {};
demand_ini = [];
% generate the inventory levels
for i = 1:m
    % true level
    [time_true_i,level_diff_true_i,level_true_i] = inventory_level(lambda,demand,t0,delta_t,Q_vector(i));
    time_true{i}=time_true_i;
    level_diff_true{i}=level_diff_true_i;
    time_true_t0{i}=[t0;time_true_i];
    level_true{i}=[Q_vector(i);level_true_i];
    % simulated level
    [time_simu_i,level_diff_simu_i,level_simu_i] = inventory_level_simulation(lambda,demand,t0,delta_t,Q_vector(i));
    time_simu{i} = time_simu_i;
    level_diff_simu{i}=level_diff_simu_i;
    time_simu_t0{i}=[t0;time_simu_i];
    % level_simu{i}=[Q_vector(i);level_simu_i];
    demand_ini(i) =Q_vector(i)/time_true_i(end);
end
%% cumulative generation
for i = 1:m
    level_diff_i=level_diff_simu{i};
    level_simu_i = [Q_vector(i);Q_vector(i) + cumsum(level_diff_i)];
    level_simu{i}=level_simu_i;
end
%% estimation
train_length = 0.8 * m;
% simulated time 1,2,3 for parameter estimation
time_train=time_simu(1:train_length);
level_diff_train=level_diff_simu(1:train_length);
level_train=level_simu(1:train_length);
Q_vector_train = Q_vector(1:train_length);
%% sls estimation
% initial lambda
lambda_sls_ini=0.0;
% lsqnonlin function setting
opt_options=optimoptions(@lsqnonlin,'Algorithm','levenberg-marquardt','MaxFunctionEvaluations',100,'FunctionTolerance',1e-8,'StepTolerance',1e-6);
% residual function of lambda under multiple orders
minobjfun = @(lambda) lambda_residual_multiQ(t0,time_train,level_diff_train,level_train,lambda);
% lambda optimazation
lambda_sls= lsqnonlin(minobjfun,lambda_sls_ini,0,0.2,opt_options);
demand_sls = lambda2par(t0,time_train,level_diff_train,level_train,lambda_sls);
pars_sls=[lambda_sls,demand_sls];
%% nls estimation
minobjfun = @(pars) residual_multiQ(t0,Q_vector_train,time_train,level_train,pars);
% optimization
pars_nls = lsqnonlin(minobjfun,[lambda_sls_ini,mean(demand_ini)],[0,0],[0.2,max(demand_ini)], opt_options);
lambda_nls = pars_nls(1);
demand_nls = pars_nls(2);
%% sls fit level
time_fit_sls = {};
time_fit_t0_sls = {};
level_fit_sls = {};
level_diff_fit_sls = {};
%
level_diff_error_sls = [];
level_error_sls = [];
for i = 1:m
    [time_fit_i,level_diff_fit_i,level_fit_i] = inventory_level(lambda_sls,demand_sls,t0,delta_t,Q_vector(i));
    time_fit_sls{i}=time_fit_i;
    level_diff_fit_sls{i}=level_diff_fit_i;
    time_fit_t0_sls{i}=[t0;time_fit_i];
    level_fit_sls{i}=[Q_vector(i);level_fit_i];
    common_value_sls = intersect(time_fit_sls{i},time_true{i});
    indice_time_fit_sls = ismember(time_fit_sls{i}, common_value_sls);
    indice_time_true_sls = ismember(time_true{i}, common_value_sls);
    level_diff_error_sls_i = abs(level_diff_fit_sls{i}(indice_time_fit_sls) - level_diff_true{i}(indice_time_true_sls));
    level_diff_error_sls(i) = mean(level_diff_error_sls_i);
    level_error_sls_i = abs(level_fit_sls{i}(indice_time_fit_sls) - level_true{i}(indice_time_true_sls));
    level_error_sls(i) = mean(level_error_sls_i);
end
level_diff_error_sls_train = mean(level_diff_error_sls(1:8));
level_diff_error_sls_test = mean(level_diff_error_sls(9:10));
level_error_sls_train = mean(level_error_sls(1:8));
level_error_sls_test = mean(level_error_sls(9:10));
%% nls fit level
time_fit_nls = {};
time_fit_t0_nls = {};
level_fit_nls = {};
level_diff_fit_nls = {};
%
level_diff_error_nls = [];
level_error_nls = [];
for i = 1:m
    [time_fit_i,level_diff_fit_i,level_fit_i] = inventory_level(lambda_nls,demand_nls,t0,delta_t,Q_vector(i));
    time_fit_nls{i}=time_fit_i;
    level_diff_fit_nls{i}=level_diff_fit_i;
    time_fit_t0_nls{i}=[t0;time_fit_i];
    level_fit_nls{i}=[Q_vector(i);level_fit_i];
    common_value_nls = intersect(time_fit_nls{i},time_true{i});
    indice_time_fit_nls = ismember(time_fit_nls{i}, common_value_nls);
    indice_time_true_nls = ismember(time_true{i}, common_value_nls);
    level_diff_error_nls_i = abs(level_diff_fit_nls{i}(indice_time_fit_nls) - level_diff_true{i}(indice_time_true_nls));
    level_diff_error_nls(i) = mean(level_diff_error_nls_i);
    level_error_nls_i = abs(level_fit_nls{i}(indice_time_fit_nls) - level_true{i}(indice_time_true_nls));
    level_error_nls(i) = mean(level_error_nls_i);
end
level_diff_error_nls_train = mean(level_diff_error_nls(1:8));
level_diff_error_nls_test = mean(level_diff_error_nls(9:10));
level_error_nls_train = mean(level_error_nls(1:8));
level_error_nls_test = mean(level_error_nls(9:10));
%% plot
% plot time vs level
finvertorydiff=figure('unit','centimeters','position',[5,5,40,20],'PaperPosition',[5,5,40,20],'PaperSize',[40,20]);
tiledlayout(2,m/2,'Padding','Compact');
%
finvertory=figure('unit','centimeters','position',[5,5,40,20],'PaperPosition',[5,5,40,20],'PaperSize',[40,20]);
tiledlayout(2,m/2,'Padding','Compact');
for i = 1:m
    figure(finvertorydiff)
    nexttile
    plot(time_true{i},level_diff_true{i},'LineWidth',1.5,'Marker','o','MarkerSize',6);
    hold on
    plot(time_simu{i},level_diff_simu{i},'LineWidth',1.5,'Marker','^','MarkerSize',6);
    plot(time_fit_nls{i},level_diff_fit_nls{i},'LineWidth',1.5,'Marker','square','MarkerSize',6);
    plot(time_fit_sls{i},level_diff_fit_sls{i},'LineWidth',1.5,'Marker','d','MarkerSize',6);
    xlabel({'Day'},'FontSize',12);
    ylabel(['Inventory change'],'FontSize',12);
    title(strcat("(",char(96 + i),") ","Ordering cycle ",num2str(i)),'FontSize',14);
    set(gca,'FontSize',12)
    if i==8
        legend(["Standard inventory change","Simulated inventory change","Fitted inventory change for NLS estimates","Fitted inventory change for SLS estimates"],'location','northoutside','FontSize',12,'NumColumns',4);
    end
    figure(finvertory)
    nexttile
    plot(time_true_t0{i},level_true{i},'LineWidth',1.5,'Marker','o','MarkerSize',6);
    hold on
    plot(time_simu_t0{i},level_simu{i},'LineWidth',1.5,'Marker','^','MarkerSize',6);
    plot(time_fit_t0_nls{i},level_fit_nls{i},'LineWidth',1.5,'Marker','square','MarkerSize',6);
    plot(time_fit_t0_sls{i},level_fit_sls{i},'LineWidth',1.5,'Marker','d','MarkerSize',6);
    xlabel({'Day'},'FontSize',12);
    ylabel(['Inventory level'],'FontSize',12);
    title(strcat("(",char(96 + i),") ","Ordering cycle ",num2str(i)),'FontSize',14);
    set(gca,'FontSize',12);
    if i==8
        legend(["Standard inventory level","Simulated inventory level","Fitted inventory level for NLS estimates","Fitted inventory level for SLS estimates"],'location','northoutside','FontSize',12,'NumColumns',4); % ,"Fitted inventory level"
    end
end
save(".\data\simu_case_pars.mat","lambda","demand","pars_nls","pars_sls");
% save figure
savefig(finvertorydiff,'.\figure\simu_case_level_diff.fig')
exportgraphics(finvertorydiff,'.\figure\simu_case_level_diff.pdf')
savefig(finvertory,'.\figure\simu_case_level.fig')
exportgraphics(finvertory,'.\figure\simu_case_level.pdf')

