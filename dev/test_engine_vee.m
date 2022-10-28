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
engine.StepSize = 20 * 1e-3;
engine.TimeSpan = [ 0 , 5 ];

engine.Solver = NewmarkBetaSolver();
engine.Solver.PredictorCorrector = SO3R3PredictorCorrector();
engine.Solver.Beta  = 1 / 4;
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

hax.XAxis.Limits = [ -rbt.NumBody , +rbt.NumBody ];
hax.YAxis.Limits = [ -rbt.NumBody , +rbt.NumBody ];
hax.ZAxis.Limits = [ -rbt.NumBody , +rbt.NumBody ];
viz.beautify(hax);
viewdimetric(hax);
drawnow();



%% Dynamics

% q0(rbt.Body{1}.Joint.PositionNumber + 1) = pi / 2;
q0dot(1)   = deg2rad(-29);
q0dot(6+1) = deg2rad(-47);
% q0dot(3 + 1) = 0.1;
% q0dot(rbt.Body{1}.Joint.VelocityNumber + 1) = deg2rad(+20);
simulate(engine, rbt, q0, q0dot, q0ddot);
s = statistics(engine);
[t, q, qdot, qddot] = output(engine);

display(time2str(elapsedTime(engine)));

% Get indices of time vector matching a 30 FPS animation
fps = 30;
[~, ind] = min(abs(t(:) - fps2t(fps, t(1), t(end))), [], 1);

hf = figure_(sprintf('%s: %s', rbt.Name, 'Dynamics State Evolution'));
ht = tiledlayout(hf, 'flow');

hax = nexttile(ht);
plot(hax, t(1:end-1), s.Iterations);

hax = nexttile(ht);
angs = quat2axang(q(1:4,:));
angs = angs(1:3,:) .* angs(4,:);
plot(hax, t, angs);
title('$q(1:4)$', 'Interpreter', 'latex');

hax = nexttile(ht);
plot(hax, t, q(5:end,:));
title('$q(5:end)$', 'Interpreter', 'latex');

hax = nexttile(ht);
plot(hax, t, qdot);
title('$\dot{q}$', 'Interpreter', 'latex');

hax = nexttile(ht);
plot(hax, t, qddot);
title('$\ddot{q}$', 'Interpreter', 'latex');

hax = nexttile(ht);
plot(hax, t(1:end-1), s.Iterations);
title('Number of iterations');

set(findobj(hf, 'Type', 'axes'), 'XLim', t([1,end]));
linkaxes(findobj(hf, 'Type', 'axes'), 'x');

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
