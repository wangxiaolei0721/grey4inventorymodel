% clear data and figure
clc;
clear;
close all;
%
load(".\data\simu_case_pars.mat");
% economic parameter
p=6.0;
c=4.0;
h=0.2;
K=100;
%% true parameter
% order cycle to be evaluated
T_eval = (1:0.2:7)';
T_interval=[1,7];
% profit corresponding to simulated parameters
profit_true = profit(lambda,demand,p,c,h,K,T_eval);
% optimal order cycle corresponding to simulated parameters
T_true_optimal = optimal_cycle(lambda,demand,p,h,K,T_interval);
% optimal order quantity corresponding to estimated parameters
Q_true_optimal = demand*T_true_optimal;
% optimal profit corresponding to simulated parameters
profit_true_optimal = profit(lambda,demand,p,c,h,K,T_true_optimal);
% profit_appro
% profit corresponding to simulated parameters
profit_appro_true = profit_appro(lambda,demand,p,c,h,K,T_eval);
% optimal order cycle corresponding to simulated parameters
T_true_appro_optimal = optimal_cycle_appro(lambda,demand,p,c,h,K);
% optimal order quantity corresponding to estimated parameters
Q_true_appro_optimal=demand*T_true_appro_optimal;
% optimal profit corresponding to simulated parameters
profit_true_appro_optimal = profit_appro(lambda,demand,p,c,h,K,T_true_appro_optimal);
%% nls estimate parameter
lambda_nls = pars_nls(1);
demand_nls = pars_nls(2);
% profit corresponding to simulated parameters
profit_nls = profit(lambda_nls,demand_nls,p,c,h,K,T_eval);
% optimal order cycle corresponding to simulated parameters
T_nls_optimal = optimal_cycle(lambda_nls,demand_nls,p,h,K,T_interval);
% optimal order quantity corresponding to estimated parameters
Q_nls_optimal=demand_nls*T_nls_optimal;
% optimal profit corresponding to simulated parameters
profit_nls_optimal = profit(lambda_nls,demand_nls,p,c,h,K,T_nls_optimal);
% profit_appro
% profit corresponding to simulated parameters
profit_appro_nls = profit_appro(lambda_nls,demand_nls,p,c,h,K,T_eval);
% optimal order cycle corresponding to simulated parameters
T_nls_appro_optimal = optimal_cycle_appro(lambda_nls,demand_nls,p,c,h,K);
% optimal order quantity corresponding to estimated parameters
Q_nls_appro_optimal=demand_nls*T_nls_appro_optimal;
% optimal profit corresponding to simulated parameters
profit_nls_appro_optimal = profit_appro(lambda_nls,demand_nls,p,c,h,K,T_nls_appro_optimal);
%% sls estimate parameter
lambda_sls = pars_sls(1);
demand_sls = pars_sls(2);
% profit corresponding to simulated parameters
profit_sls = profit(lambda_sls,demand_sls,p,c,h,K,T_eval);
% optimal order cycle corresponding to simulated parameters
T_sls_optimal = optimal_cycle(lambda_sls,demand_sls,p,h,K,T_interval);
% optimal order quantity corresponding to estimated parameters
Q_sls_optimal = demand_sls*T_sls_optimal;
% optimal profit corresponding to simulated parameters
profit_sls_optimal = profit(lambda_sls,demand_sls,p,c,h,K,T_sls_optimal);
%
% profit_appro
% profit corresponding to simulated parameters
profit_appro_sls = profit_appro(lambda_sls,demand_sls,p,c,h,K,T_eval);
% optimal order cycle corresponding to simulated parameters
T_sls_appro_optimal = optimal_cycle_appro(lambda_sls,demand_sls,p,c,h,K);
% optimal order quantity corresponding to estimated parameters
Q_sls_appro_optimal=demand_sls*T_sls_appro_optimal;
% optimal profit corresponding to simulated parameters
profit_sls_appro_optimal = profit_appro(lambda_sls,demand_sls,p,c,h,K,T_sls_appro_optimal);
%% plot
figure('unit','centimeters','position',[0,0,40,15],'PaperPosition',[0,0,40,15],'PaperSize',[40,15]);
tile=tiledlayout(1,3,'Padding','Compact');
legends=["Exact profit",...
    "Approimate profit",...
    ];
%%
nexttile
plot(T_eval,profit_true,'LineStyle','-','LineWidth',2,'Marker','o','MarkerSize',6);
hold on
plot(T_eval,profit_appro_true,'LineStyle','-','LineWidth',2,'Marker','^','MarkerSize',6);
%
plot(T_true_optimal,profit_true_optimal,'LineStyle','none','LineWidth',2,'Marker','p','MarkerSize',8,'Color','r');
plot(T_true_appro_optimal,profit_true_appro_optimal,'LineStyle','none','LineWidth',2,'Marker','p','MarkerSize',8,'Color','g');
%
xlabel({'Day'},'FontSize',14);
ylabel(['Profit'],'FontSize',14);
title({'(a) Profit for simulation parameters'},'FontSize',16);
set(gca,'FontSize',14,'Ylim',[-40,25]) % ,'Xlim',[-0.5,7.5],'Ylim',[0,850]
legend(legends,'location','best','FontSize',12);
grid minor
%
nexttile
plot(T_eval,profit_nls,'LineStyle','-','LineWidth',2,'Marker','^','MarkerSize',6);
hold on
plot(T_eval,profit_appro_nls,'LineStyle','-','LineWidth',2,'Marker','^','MarkerSize',6);
%
plot(T_nls_optimal,profit_nls_optimal,'LineStyle','none','LineWidth',2,'Marker','p','MarkerSize',8,'Color','r');
plot(T_nls_appro_optimal,profit_nls_appro_optimal,'LineStyle','none','LineWidth',2,'Marker','p','MarkerSize',8,'Color','g');
%
xlabel({'Day'},'FontSize',14);
ylabel(['Profit'],'FontSize',14);
title({'(b) Profit for NLS estimates'},'FontSize',16);
set(gca,'FontSize',14,'Ylim',[-40,25]) % ,'Xlim',[-0.5,7.5],'Ylim',[0,850]
legend(legends,'location','best','FontSize',12);
grid minor
%% plot
nexttile
%
hold on;
plot(T_eval,profit_sls,'LineStyle','-','LineWidth',2,'Marker','^','MarkerSize',6);
plot(T_eval,profit_appro_sls,'LineStyle','-','LineWidth',2,'Marker','^','MarkerSize',6);
%
plot(T_sls_optimal,profit_sls_optimal,'LineStyle','none','LineWidth',2,'Marker','p','MarkerSize',8,'Color','r');
plot(T_sls_appro_optimal,profit_sls_appro_optimal,'LineStyle','none','LineWidth',2,'Marker','p','MarkerSize',8,'Color','g');
%
xlabel({'Day'},'FontSize',14);
ylabel(['Profit'],'FontSize',14);
title({'(c) Profit for SLS estimates'},'FontSize',16);
set(gca,'FontSize',14,'Ylim',[-40,25]) % ,'Ylim',[0,850]
legend(legends,'location','best','FontSize',12);
grid minor
% save figure
savefig(gcf,'.\figure\opt_case.fig')
exportgraphics(gcf,'.\figure\opt_case.pdf')


