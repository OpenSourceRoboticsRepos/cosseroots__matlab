rbt = SMMSFactory.NPendulum(2, true);
rbt.Gravity = [ 0.0 ; 0.0 ; 0.0 ];

engine = SimulationEngine();
engine.Solver = NewmarkBetaSolver();
engine.StepSize = 0.02;
engine.TimeSpan = [ 0 , 10 ];

engine.Solver.PredictorCorrector = SO3R3PredictorCorrector();
engine.Solver.Beta  = 1 / 4;
engine.Solver.Gamma = 1 / 2;

q0     = configurationHome(rbt);
% q0     = configurationRand(rbt);
q0dot   = zeros(rbt.VelocityNumber, 1);
% q0dot  = 1/2 * ones(rbt.VelocityNumber, 1);
q0dot(2) = 1;
% q0dot(end) = deg2rad(1);
% q0dot  = 0.001 * ( rand(rbt.VelocityNumber, 1) - 0.5 );
q0ddot = zeros(rbt.VelocityNumber, 1);

hf = figure(123);
clf(hf);
hax = axes(hf);
cla(hax);
draw(rbt, hax, q0);
viz.beautify(hax);
viewdimetric(hax);



%% 

simulate(engine, rbt, q0, q0dot, q0ddot);

display(time2str(elapsedTime(engine)));



%% 

[t, q, qdot, qddot] = output(engine);
nt = numel(t);

T      = zeros(4, 4, rbt.NumBody, nt);
eta    = zeros(6, rbt.NumBody, nt);
etadot = zeros(6, rbt.NumBody, nt);
for it = 1:nt
  [T(:,:,:,it), eta(:,:,it), etadot(:,:,it)] = forwardRNEA(rbt, q(:,it), qdot(:,it), qddot(:,it));
end

hf = figure(123123);
clf(hf);
hax = axes(hf);
cla(hax);
tiledlayout('flow');
nexttile();
axang = tform2axang(squeeze(T(:,:,1,:)));
uvw = axang(1:3,:) .* axang(4,:);
xyz = tform2trvec(squeeze(T(:,:,1,:)));
plot(t, uvw, t, xyz);
legend({'u', 'v', 'w', 'x', 'y', 'z'});
nexttile();
plot(t, squeeze(eta(:,1,:)));
legend({'u', 'v', 'w', 'x', 'y', 'z'});
nexttile();
plot(t, squeeze(etadot(:,1,:)));
legend({'u', 'v', 'w', 'x', 'y', 'z'});

hf = figure(234);
clf(hf);
hax = axes(hf);
cla(hax);
viz.beautify(hax);
viewdimetric(hax);
hax.XAxis.Limits = [ -rbt.NumBody , +rbt.NumBody ];
hax.YAxis.Limits = [ -rbt.NumBody , +rbt.NumBody ];
hax.ZAxis.Limits = [ -rbt.NumBody , +rbt.NumBody ];
hax.NextPlot = 'add';
animate(rbt, hax, t, q);
