% clear data and figure
clc;
clear;
close all;
%% model setting
% deterioration parameters
lambda=0.08;
demand=50;
%
pars_true = [lambda;demand];
%% simulation parameters
% the time of order arrival
t0=0;
% the time resolution
delta_t=1;
% order cycles
m=10;
% data storage
pars_sls=[];
pars_nls=[];
%
level_diff_error_sls = [];
level_error_sls = [];
%
level_diff_error_nls = [];
level_error_nls = [];
for j=1:1000
    % random seed
    rng(j)
    % the order quantity
    Q_vector=300+randi([0,60],m,1);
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
    %% data partitioning
    train_length = 0.8 * m;
    % simulated time 1,2,3 for parameter estimation
    time_train=time_simu(1:train_length);
    level_diff_train=level_diff_simu(1:train_length);
    level_train=level_simu(1:train_length);
    Q_vector_train = Q_vector(1:train_length);
    %% parameter estimation
    % initial lambda
    lambda_sls_ini=0;
    % lsqnonlin function setting
    opt_options=optimoptions(@lsqnonlin,'Algorithm','levenberg-marquardt','MaxFunctionEvaluations',100,'FunctionTolerance',1e-8,'StepTolerance',1e-6);
    % residual function of lambda under multiple orders
    minobjfun = @(lambda) lambda_residual_multiQ(t0,time_train,level_diff_train,level_train,lambda);
    % lambda optimization
    lambda_sls= lsqnonlin(minobjfun,lambda_sls_ini,0,0.2,opt_options);
    demand_sls = lambda2par(t0,time_train,level_diff_train,level_train,lambda_sls);
    %
    pars_sls(1:2,j) = [lambda_sls;demand_sls];
    % residual function of lambda under multiple orders
    minobjfun = @(pars) residual_multiQ(t0,Q_vector_train,time_train,level_train,pars);
    % optimization
    lambda_nls_ini=0;
    pars_nls0 = lsqnonlin(minobjfun,[lambda_nls_ini,mean(demand_ini)],[0,0],[0.2,max(demand_ini)], opt_options);
    lambda_nls = pars_nls0(1);
    demand_nls = pars_nls0(2);
    pars_nls(1:2,j) = pars_nls0';
    save(".\data\parameter.mat","pars_true","pars_sls","pars_nls");
    %% fitted level
    time_fit_sls = {};
    time_fit_t0_sls = {};
    level_fit_sls = {};
    level_diff_fit_sls = {};
    %
    time_fit_nls = {};
    time_fit_t0_nls = {};
    level_fit_nls = {};
    level_diff_fit_nls = {};
    %%
    for i = 1:m
        [time_fit_i_sls,level_diff_fit_i_sls,level_fit_i_sls] = inventory_level(lambda_sls,demand_sls,t0,delta_t,Q_vector(i));
        time_fit_sls{i}=time_fit_i_sls;
        level_diff_fit_sls{i}=level_diff_fit_i_sls;
        time_fit_t0_sls{i}=[t0;time_fit_i_sls];
        level_fit_sls{i}=[Q_vector(i);level_fit_i_sls];
        common_value_sls = intersect(time_fit_sls{i},time_true{i});
        indice_time_fit_sls = ismember(time_fit_sls{i}, common_value_sls);
        indice_time_true_sls = ismember(time_true{i}, common_value_sls);
        level_diff_error_sls_i = abs(level_diff_fit_sls{i}(indice_time_fit_sls) - level_diff_true{i}(indice_time_true_sls));
        level_diff_error_sls(i,j) = mean(level_diff_error_sls_i);
        level_error_sls_i = abs(level_fit_sls{i}(indice_time_fit_sls) - level_true{i}(indice_time_true_sls));
        level_error_sls(i,j) = mean(level_error_sls_i);
        %
        [time_fit_i_nls,level_diff_fit_i_nls,level_fit_i_nls] = inventory_level(lambda_nls,demand_nls,t0,delta_t,Q_vector(i));
        time_fit_nls{i}=time_fit_i_nls;
        level_diff_fit_nls{i}=level_diff_fit_i_nls;
        time_fit_t0_nls{i}=[t0;time_fit_i_nls];
        level_fit_nls{i}=[Q_vector(i);level_fit_i_nls];
        common_value_nls = intersect(time_fit_nls{i},time_true{i});
        indice_time_fit_nls = ismember(time_fit_nls{i}, common_value_nls);
        indice_time_true_nls = ismember(time_true{i}, common_value_nls);
        level_diff_error_nls_i = abs(level_diff_fit_nls{i}(indice_time_fit_nls) - level_diff_true{i}(indice_time_true_nls));
        level_diff_error_nls(i,j) = mean(level_diff_error_nls_i);
        level_error_nls_i = abs(level_fit_nls{i}(indice_time_fit_nls) - level_true{i}(indice_time_true_nls));
        level_error_nls(i,j) = mean(level_error_nls_i);
    end
end
% boxplot
xtitle = ["(a) lambda","(b) demand"];
labels = ["NLS estimates", "SLS estimates"];
fig_pars = figure('unit','centimeters','position',[10,10,30,10],'PaperPosition',[0, 0, 30,10],'PaperSize',[30,10]);
for i = 1:2
    subplot(1,2,i);
    par_compare = [pars_nls(i,:)', pars_sls(i,:)'];
    boxplot(par_compare,'Labels',labels);
    yline(pars_true(i),'r--','LineWidth',1.5);
    set(findobj(gca,'Type','Line'),'LineWidth',1.5);
    set(gca,'FontSize',12);
    title(gca, xtitle(i), 'FontSize',14);
    grid minor
end
fig_error = figure('unit','centimeters', ...
    'position',[10,0,30,20], ...
    'PaperPosition',[0, 0, 30,20], ...
    'PaperSize',[30,20]);
%% ===================== 1. level diff train =====================
subplot(2,2,1);
level_diff_error_nls_train = level_diff_error_nls(1:6,:);
level_diff_error_sls_train = level_diff_error_sls(1:6,:);
level_diff_error_nls_train = level_diff_error_nls_train(:);
level_diff_error_sls_train = level_diff_error_sls_train(:);
level_diff_error_train = [level_diff_error_nls_train,level_diff_error_sls_train];
boxplot(level_diff_error_train,'Labels',labels);
ylim([0,10]);
set(findobj(gca,'Type','Line'),'LineWidth',1.5);
set(gca,'FontSize',12);
title("(a) level change train error",'FontSize',14);
grid minor
%% ===================== 2. level diff test =====================
subplot(2,2,2);
level_diff_error_nls_test = level_diff_error_nls(7:end,:);
level_diff_error_sls_test = level_diff_error_sls(7:end,:);
level_diff_error_nls_test = level_diff_error_nls_test(:);
level_diff_error_sls_test = level_diff_error_sls_test(:);
level_diff_error_test = [level_diff_error_nls_test,level_diff_error_sls_test];
boxplot(level_diff_error_test,'Labels',labels);
ylim([0,10]);
set(findobj(gca,'Type','Line'),'LineWidth',1.5);
set(gca,'FontSize',12);
title("(b) level change test error",'FontSize',14);
grid minor
%% ===================== 3. level train =====================
subplot(2,2,3);
level_error_nls_train = level_error_nls(1:6,:);
level_error_sls_train = level_error_sls(1:6,:);
level_error_nls_train = level_error_nls_train(:);
level_error_sls_train = level_error_sls_train(:);
level_error_train = [level_error_nls_train,level_error_sls_train];
boxplot(level_error_train,'Labels',labels);
ylim([0,20]);
set(findobj(gca,'Type','Line'),'LineWidth',1.5);
set(gca,'FontSize',12);
title("(c) level train error",'FontSize',14);
grid minor
%% ===================== 4. level test =====================
subplot(2,2,4);
level_error_nls_test = level_error_nls(7:end,:);
level_error_sls_test = level_error_sls(7:end,:);
level_error_nls_test = level_error_nls_test(:);
level_error_sls_test = level_error_sls_test(:);
level_error_test = [level_error_nls_test,level_error_sls_test];
boxplot(level_error_test,'Labels',labels);
ylim([0,20]);
set(findobj(gca,'Type','Line'),'LineWidth',1.5);
set(gca,'FontSize',12);
title("(d) level test error",'FontSize',14);
grid minor
%
savefig(fig_pars,'.\figure\simulation_pars.fig')
exportgraphics(fig_pars,'.\figure\simulation_pars.pdf')
savefig(fig_error,'.\figure\simulation_error.fig')
exportgraphics(fig_error,'.\figure\simulation_error.pdf')



