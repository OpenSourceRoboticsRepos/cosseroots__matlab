function test_engine_manipulator()
%% TEST_ENGINE_MANIPULATOR



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-10-27
% Changelog:
%   2022-10-27
%       * Initial release



%% Initialization

rbt = SMMSFactory.Manipulator();
rbt.Gravity = [ 0.0 ; 0.0 ; 0.0 ];

engine = SimulationEngine();
engine.StepSize = 1 / 25;
engine.TimeSpan = [ 0 , 10 ];

engine.Solver = NewmarkBetaSolver();
engine.Solver.Predictor = VectorSpacePredictor();
engine.Solver.Corrector = VectorSpaceCorrector();
engine.Solver.Beta  = 1 / 4;
engine.Solver.Gamma = 1 / 2;

t0 = 1.0;
T = engine.TimeSpan(2) / 2;

engine.Environment = Environment();
engine.Environment = ManipulatorEnvironment(@(t_) lerp(zeros(6, 1), delta(6, 6), ( t_ - t0 ) / T));

rod = rbt.Body{1}.Joint;

q0     = configurationHome(rbt);
q0dot  = zeros(rbt.VelocityNumber, 1);
q0ddot = zeros(rbt.VelocityNumber, 1);



%% Statics

% Find figure or create new
hf = figure_(sprintf('%s: %s', rbt.Name, 'Statics'));
hax = axes(hf);
% cla(hax);

% fax = 2;
% q0((fax - 1) * rod.StrainNumber + 1) = rod.Length * 1/4 * pi;
draw(rbt, hax, q0);

viz.beautify(hax);
viewdimetric(hax);
drawnow();



%% Dynamics

% q0(rbt.Body{1}.Joint.PositionNumber + 1) = pi / 2;
% q0dot(1) = deg2rad(10);
% q0dot(3 + 1) = 0.1;
% q0dot(rbt.Body{1}.Joint.VelocityNumber + 1) = deg2rad(2);
% fax = 2;
% q0((fax - 1) * rod.StrainNumber + 1) = rod.Length * pi;
% q0dot((fax - 1) * rbt.Body{1}.Joint.StrainNumber + 1) = deg2rad(45);

engine.Tree = rbt;
engine.Q0     = q0;
engine.Q0dot  = q0dot;
engine.Q0ddot = q0ddot;

while ~isDone(engine)
  step(engine);
end

display(time2str(totalTime(engine)));

[t, q, qdot, qddot] = result(engine);

hf = figure_(sprintf('%s: %s', rbt.Name, 'Dynamics State Evolution'));
ht = tiledlayout(hf, 'flow');

hax = [ nexttile(ht) , nexttile(ht) , nexttile(ht) ];

set( ...
    hax ...
  , 'XLim', t([1,end]) ...
);
xlabel(hax, 'Time $t / \mathrm{s}$', 'Interpreter', 'latex');
linkaxes(hax, 'x');

plot(hax(1), t, q);
title('$q$', 'Interpreter', 'latex');

plot(hax(2), t, qdot);
title('$\dot{q}$', 'Interpreter', 'latex');

plot(hax(3), t, qddot);
title('$\ddot{q}$', 'Interpreter', 'latex');

drawnow();

hf = figure_(sprintf('%s: %s', rbt.Name, 'Dynamics Animation'));
hax = axes(hf);
% cla(hax);

viz.beautify(hax);
viewdimetric(hax);
hax.XAxis.Limits = 1.05 * [ -rbt.NumBody , +rbt.NumBody ];
hax.YAxis.Limits = 1.05 * [ -rbt.NumBody , +rbt.NumBody ];
hax.ZAxis.Limits = 1.05 * [ -rbt.NumBody , +rbt.NumBody ];
hax.NextPlot = 'add';
drawnow();
animate(rbt, hax, t, q);


end


function hf = figure_(name, varargin)
%% FIGURE_


hf = findobj('Name', name, 'Type', 'figure');
if isempty(hf)
  hf = figure('Name', name, varargin{:});
end

clf(hf);
figure(hf);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
