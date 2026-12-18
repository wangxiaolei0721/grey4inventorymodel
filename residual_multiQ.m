function Residual = residual_multiQ(t0,Q_vector_train,time_train,level_train,pars)
% residual function of lambda under multiple orders
% input parameter:
% t0: the time of order arrival
% time_train: the sample time
% Q_vector_train: order quantity vector
% level_diff_train: level changes
% lambda: decay rate
% output parameter
% residual: residual vector of derivative

lambda = pars(1);
demand = pars(2);
cell_length=length(time_train);
residual = {};
for i = 1:cell_length
    Q = Q_vector_train(i);
    time_i=[t0;time_train{i}];
    level_i=level_train{i};
    % computing residual
    level_i_fit = demand * (t0-time_i).*exp(-lambda*(time_i-t0))+Q*exp(-lambda*(time_i-t0));
    residual{i} = level_i - level_i_fit;
end
% 
Residual = vertcat(residual{:});


end

