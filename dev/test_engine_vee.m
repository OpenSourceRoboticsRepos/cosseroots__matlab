function test_engine_vee()
%% TEST_ENGINE_VEE



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-10-27
% Changelog:
%   2022-10-27
%       * Initial release



%% Initialization

rbt = SMMSFactory.Vee();
rbt.Gravity = [ 0.0 ; 0.0 ; 0.0 ];

engine = SimulationEngine();
engine.StepSize = 5 * 1e-3;
engine.TimeSpan = [ 0 , 5 ];

engine.Solver = NewmarkBetaSolver();
engine.Solver.PredictorCorrector = SO3R3PredictorCorrector();
engine.Solver.Beta  = 1 / 6;
engine.Solver.Gamma = 1 / 2;
engine.Solver.FunctionTolerance = 1e-18;
engine.Solver.StepTolerance     = 1e-12;

q0     = configurationHome(rbt);
q0dot  = zeros(rbt.VelocityNumber, 1);
q0ddot = zeros(rbt.VelocityNumber, 1);



%% Statics

% Find figure or create new
hf = figure_(sprintf('%s: %s', rbt.Name, 'Statics'));
hax = axes(hf);
% cla(hax);

draw(rbt, hax, q0);

viz.beautify(hax);
viewdimetric(hax);
drawnow();



%% Dynamics

% q0(rbt.Body{1}.Joint.PositionNumber + 1) = pi / 2;
q0dot(2)   = deg2rad(+7);
q0dot(end) = deg2rad(-3);
% q0dot(3 + 1) = 0.1;
% q0dot(rbt.Body{1}.Joint.VelocityNumber + 1) = deg2rad(+20);
simulate(engine, rbt, q0, q0dot, q0ddot);
s = statistics(engine);

display(time2str(elapsedTime(engine)));

[t, q, qdot, qddot] = output(engine);

% Get indices of time vector matching a 30 FPS animation
fps = 30;
[~, ind] = min(abs(t(:) - fps2t(fps, t(1), t(end))), [], 1);

hf = figure_(sprintf('%s: %s', rbt.Name, 'Dynamics State Evolution'));
ht = tiledlayout(hf, 'flow');

hax = [ nexttile(ht) , nexttile(ht) , nexttile(ht) , nexttile(ht) ];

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

plot(hax(4), t(1:end-1), s.Iterations);
title('Number of iterations');

drawnow();

hf = figure_(sprintf('%s: %s', rbt.Name, 'Dynamics Animation'));
hax = axes(hf);
% cla(hax);

viz.beautify(hax);
viewdimetric(hax);
hax.XAxis.Limits = [ -rbt.NumBody , +rbt.NumBody ];
hax.YAxis.Limits = [ -rbt.NumBody , +rbt.NumBody ];
hax.ZAxis.Limits = [ -rbt.NumBody , +rbt.NumBody ];
hax.NextPlot = 'add';
drawnow();
animate(rbt, hax, t(ind), q(:,ind));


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
