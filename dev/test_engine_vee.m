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
engine.StepSize = 50 * 1e-3;
engine.TimeSpan = [ 0 , 10 ];

engine.Solver = NewmarkBetaSolver();
engine.Solver.PredictorCorrector = SO3R3PredictorCorrector();
engine.Solver.Beta  = 1 / 4;
engine.Solver.Gamma = 1 / 2;
engine.Solver.FunctionTolerance = 1e-18;
engine.Solver.StepTolerance     = 1e-12;

engine.BodyForcesFun = @bodyForces;

q0     = configurationHome(rbt);
q0dot  = zeros(rbt.VelocityNumber, 1);
q0ddot = zeros(rbt.VelocityNumber, 1);



%% Statics

% Find figure or create new
hf = figure_(sprintf('%s: %s', rbt.Name, 'Statics'));
hax = axes(hf);
% cla(hax);

draw(rbt, hax, configurationRand(rbt));

% hax.XAxis.Limits = [ -rbt.NumBody , +rbt.NumBody ];
% hax.YAxis.Limits = [ -rbt.NumBody , +rbt.NumBody ];
% hax.ZAxis.Limits = [ -rbt.NumBody , +rbt.NumBody ];
viz.beautify(hax);
viewdimetric(hax);
drawnow();



%% Dynamics


% q0(rbt.Body{1}.Joint.PositionNumber + 1) = pi / 2;
% q0dot(1)   = deg2rad(-29);
% q0dot(6+1) = deg2rad(+59);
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
title('Number of iterations');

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
Fext = bodyForces(rbt, t, [], []);
plot(hax, t, squeeze(Fext(:,1,:)));
title('$F_{1}^{\mathrm{ext}}$', 'Interpreter', 'latex');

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


function Fext = bodyForces(ngn, tree, q, qdot)
%% BODYFORCES


t = currentTime(ngn);

nt = numel(t);

Fext = zeros(6, tree.NumBody, nt);

fmax = [ ...
   0.0 ; ...
   0.0 ; ...
   0.0 ; ...
   0.0 ; ...
   0.0 ; ...
  +1.0 ; ...
];
fmax = padarray(fmax, 6 - size(fmax, 1), 0, 'pre');


% Indices of where force is active
indactive = t < 1;
tactive = t(indactive);

nb = tree.NumBody;

% If the force is active
if sum(indactive)
  % Interpolate force on body
  fbdy = lerp(zeros(6, 1), fmax, tactive);
  
  % Get each joint's transformations of initial state
  T0 = forwardRNEA(tree, ngn.Q0);
  
  % Loop over each body to calculate its "gravityTorque" initial force
  for ib = 1:nb
    % Point of action: force on joint
    Tb = eye(4, 4);
    % Point of action: force on body
    % Transformation from body's initial state into joint's state
    Tb = tformmul(T0(:,:,ib), tree.Body{ib}.Joint.BodyToJointTransform);

    % External force as seen by joint in base coordinates
    Fext(:,ib,indactive) = permute(permute(Ad(tform2inv(Tb)), [2, 1, 3]) * fbdy, [1, 3, 2]);
    
  end
  
end

end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
