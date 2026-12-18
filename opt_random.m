% clear data and figure
clc;
clear;
close all;
tic
% 利润一个
% 近似利润一个
% 对比3个方面 利润，最优周期，最优订货量
% 每个包括两个，一个参数是本文的，一个参数是非线性LS得到的
%% model setting
% load estimated parameters
load(".\data\parameter.mat");
%% economic order quantity
p=6.0;
c=4.0;
h=0.2;
K=100;
% order cycle interval
T_interval = [1,7];
%% profit for true parameter
lambda = pars_true(1);
demand = pars_true(2);
% profit
% optimal order cycle corresponding to simulated parameters
T_true_optimal = optimal_cycle(lambda,demand,p,h,K,T_interval);
% optimal order quantity corresponding to estimated parameters
Q_true_optimal = demand*T_true_optimal;
% optimal profit corresponding to simulated parameters
profit_true_optimal = profit(lambda,demand,p,c,h,K,T_true_optimal);
% profit_appro
% optimal order cycle corresponding to simulated parameters
T_true_appro_optimal = optimal_cycle_appro(lambda,demand,p,c,h,K);
% optimal order quantity corresponding to estimated parameters
Q_true_appro_optimal=demand*T_true_appro_optimal;
% optimal profit corresponding to simulated parameters
profit_true_appro_optimal = profit_appro(lambda,demand,p,c,h,K,T_true_appro_optimal);
%% multi pars
T_opt_sls = [];
Q_opt_sls = [];
profit_opt_sls = [];
%
T_opt_nls = [];
Q_opt_nls = [];
profit_opt_nls = [];
%%
for i =1:1000
    %%
    pars_i=pars_sls(:,i);
    lambda_sls = pars_i(1);
    demand_sls = pars_i(2);
    % optimal order cycle corresponding to simulated parameters
    T_sls_optimal = optimal_cycle(lambda_sls,demand_sls,p,h,K,T_interval);
    % optimal order quantity corresponding to estimated parameters
    Q_sls_optimal = demand_sls*T_sls_optimal;
    % optimal profit corresponding to simulated parameters
    profit_sls_optimal = profit(lambda_sls,demand_sls,p,c,h,K,T_sls_optimal);
    T_opt_sls(i,1) = T_sls_optimal;
    Q_opt_sls(i,1) = Q_sls_optimal;
    profit_opt_sls(i,1) = profit_sls_optimal;
    %%
    pars_i=pars_nls(:,i);
    lambda_nls = pars_i(1);
    demand_nls = pars_i(2);
    %% solve
    % optimal order cycle corresponding to simulated parameters
    T_nls_optimal = optimal_cycle(lambda_nls,demand_nls,p,h,K,T_interval);
    % optimal order quantity corresponding to estimated parameters
    Q_nls_optimal = demand_nls*T_nls_optimal;
    % optimal profit corresponding to simulated parameters
    profit_nls_optimal = profit(lambda_nls,demand_nls,p,c,h,K,T_nls_optimal);
    T_opt_nls(i,1) = T_nls_optimal;
    Q_opt_nls(i,1) = Q_nls_optimal;
    profit_opt_nls(i,1) = profit_nls_optimal;
end
%% multi pars
T_appro_opt_sls = [];
Q_appro_opt_sls = [];
profit_appro_opt_sls = [];
%
T_appro_opt_nls = [];
Q_appro_opt_nls = [];
profit_appro_opt_nls = [];
%%
for i =1:1000
    %%
    pars_i=pars_sls(:,i);
    lambda_sls = pars_i(1);
    demand_sls = pars_i(2);
    % optimal order cycle corresponding to simulated parameters
    T_appro_sls_optimal = optimal_cycle_appro(lambda_sls,demand_sls,p,c,h,K);
    % optimal order quantity corresponding to estimated parameters
    Q_appro_sls_optimal = demand_sls*T_appro_sls_optimal;
    % optimal profit corresponding to simulated parameters
    profit_appro_sls_optimal = profit(lambda_sls,demand_sls,p,c,h,K,T_appro_sls_optimal);
    T_appro_opt_sls(i,1) = T_appro_sls_optimal;
    Q_appro_opt_sls(i,1) = Q_appro_sls_optimal;
    profit_appro_opt_sls(i,1) = profit_appro_sls_optimal;
    %%
    pars_i=pars_nls(:,i);
    lambda_nls = pars_i(1);
    demand_nls = pars_i(2);
    %% solve
    % optimal order cycle corresponding to simulated parameters
    T_appro_nls_optimal = optimal_cycle_appro(lambda_nls,demand_nls,p,c,h,K);
    % optimal order quantity corresponding to estimated parameters
    Q_appro_nls_optimal = demand_nls*T_appro_nls_optimal;
    % optimal profit corresponding to simulated parameters
    profit_appro_nls_optimal = profit(lambda_nls,demand_nls,p,c,h,K,T_appro_nls_optimal);
    T_appro_opt_nls(i,1) = T_appro_nls_optimal;
    Q_appro_opt_nls(i,1) = Q_appro_nls_optimal;
    profit_appro_opt_nls(i,1) = profit_appro_nls_optimal;
end
%% boxplot
labels = ["NLS estimates", "SLS estimates"];
figure('unit','centimeters','position',[0,0,30,12],'PaperPosition',[0,0,30,12],'PaperSize',[30,12]);
subplot(1,3,1);
order_compare = [T_opt_nls,T_opt_sls];
boxplot(order_compare,'Labels',labels);
hold on;
yline(double(T_true_optimal),'r--','LineWidth',1.5);
set(findobj(gca,'Type','Line'),'LineWidth',1.5);
set(gca,'FontSize',12);
title(gca, "(a) Replenishment cycle", 'FontSize',14);
grid minor
subplot(1,3,2);
quantity_compare = [Q_opt_nls,Q_opt_sls];
boxplot(quantity_compare,'Labels',labels);
hold on;
yline(double(Q_true_optimal),'r--','LineWidth',1.5);
set(findobj(gca,'Type','Line'),'LineWidth',1.5);
set(gca,'FontSize',12);
title(gca, "(b) Order quantity", 'FontSize',14);
grid minor
subplot(1,3,3);
profit_compare = [profit_opt_nls,profit_opt_sls];
boxplot(profit_compare,'Labels',labels);
hold on;
yline(double(profit_true_optimal),'r--','LineWidth',1.5);
set(findobj(gca,'Type','Line'),'LineWidth',1.5);
set(gca,'FontSize',12);
title(gca, "(c) Profit", 'FontSize',14);
grid minor
savefig(gcf,'.\figure\opt_simu.fig')
exportgraphics(gcf,'.\figure\opt_simu.pdf')
%
figure('unit','centimeters','position',[0,0,30,12],'PaperPosition',[0,0,30,12],'PaperSize',[30,12]);
subplot(1,3,1);
order_compare = [T_appro_opt_nls,T_appro_opt_sls];
boxplot(order_compare,'Labels',labels);
hold on;
yline(double(T_true_appro_optimal),'r--','LineWidth',1.5);
set(findobj(gca,'Type','Line'),'LineWidth',1.5);
set(gca,'FontSize',12);
title(gca, "(a) Replenishment cycle", 'FontSize',14);
grid minor
subplot(1,3,2);
quantity_compare = [Q_appro_opt_nls,Q_appro_opt_sls];
boxplot(quantity_compare,'Labels',labels);
hold on;
yline(double(Q_true_appro_optimal),'r--','LineWidth',1.5);
set(findobj(gca,'Type','Line'),'LineWidth',1.5);
set(gca,'FontSize',12);
title(gca, "(b) Order quantity", 'FontSize',14);
grid minor
subplot(1,3,3);
profit_compare = [profit_appro_opt_nls,profit_appro_opt_sls];
boxplot(profit_compare,'Labels',labels);
hold on;
yline(double(profit_true_appro_optimal),'r--','LineWidth',1.5);
set(findobj(gca,'Type','Line'),'LineWidth',1.5);
set(gca,'FontSize',12);
title(gca, "(c) Approximate profit", 'FontSize',14);
grid minor
%
savefig(gcf,'.\figure\opt_simu_appro.fig')
exportgraphics(gcf,'.\figure\opt_simu_appro.pdf')
toc





