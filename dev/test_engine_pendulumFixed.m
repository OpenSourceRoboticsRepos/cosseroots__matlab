rbt = SMMSFactory.NPendulum(6);
rbt.Gravity = [ 0.0 ; 0.0 ; -1.0 ];

engine = SimulationEngine();
engine.Solver = NewmarkBetaSolver();
engine.StepSize = 1/25;
engine.TimeSpan = [ 0 , 10 ];

engine.Solver.PredictorCorrector = VectorSpacePredictorCorrector();
engine.Solver.Beta  = 1 / 4;
engine.Solver.Gamma = 1 / 2;

q0     = configurationHome(rbt);
% q0     = configurationRand(rbt);
q0dot  = zeros(rbt.VelocityNumber, 1);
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

[t, q, qdot] = output(engine);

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
