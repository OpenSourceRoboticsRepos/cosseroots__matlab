function test_engine_locomotor()
%% TEST_ENGINE_LOCOMOTOR



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-10-27
% Changelog:
%   2022-10-27
%       * Initial release



%% Initialization

rbt = smmsfactory(2);
rbt.Gravity = [ 0.0 ; 0.0 ; 0.0 ];

engine = SimulationEngine();
engine.StepSize = 20 * 1e-3;
engine.TimeSpan = [ 0 , 5 ];

engine.Solver = NewmarkBetaSolver();
engine.Solver.PredictorCorrector = SO3R3PredictorCorrector();
engine.Solver.Beta  = 1 / 4;
engine.Solver.Gamma = 1 / 2;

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

a = rbt.PositionMap;

% Initial velocities of free joint
% q0dot(1) = 1.0;
% q0dot(2) = 1.0;
% q0dot(3) = 1.0;
% Initial velocities of soft joint

fax = 3;
jnt = 2;
q0dot(a(jnt,1) + (fax - 1) * rbt.Body{jnt}.Joint.StrainNumber) = 2.0;

fax = 2;
jnt = 3;
q0dot(a(jnt,1) + (fax - 1) * rbt.Body{jnt}.Joint.StrainNumber) = -2.0;

simulate(engine, rbt, q0, q0dot, q0ddot);

display(time2str(elapsedTime(engine)));

[t, q, qdot, qddot] = output(engine);

% Get indices of time vector matching a 30 FPS animation
fps = 30;
[~, ind] = min(abs(t(:) - fps2t(fps, t(1), t(end))), [], 1);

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


function rbt = smmsfactory(ns)
%% SMMSFACTORY


rbt = SMMS('Locomotor');

m = 1.0;
w = 0.1;
d = 0.1;
h = 0.1;
% Create bodies
body1 = RigidBody( ...
    'Body1' ...
  , 'Visual', { RigidBodyVisual.cuboid('Shell', w, d, h) } ...
  , 'Mass', m ...
  , 'InertiaTensor', 1 / 12 * m .* diag([ d*d + h*h , w*w + h*h , w*w + d*d ]) ...
);
body1.Joint = FreeJoint('Joint1');
addBody(rbt, body1, rbt.Ground.Name);

pbody = body1;

for is = 1:ns
  body2 = RigidBody( ...
      'Body2' ...
    , 'Visual', { RigidBodyVisual.cuboid('Shell', w, d, h) } ...
    , 'Mass', m ...
    , 'InertiaTensor', 1 / 12 * m .* diag([ d*d + h*h , w*w + h*h , w*w + d*d ]) ...
  );

  BasisFunction = LegendrePolynomial(2);
  AllowedStrain = cosseroots.model2allowedstrains('inextensible', 'kirchhoff');
  Diameter = 0.07;
  VisualShape = viz.body.Circle('Diameter', Diameter);
  CrossSectionArea = area(VisualShape);
  [PlanarMomentOfArea, PolarMomentOfArea] = momentofarea(VisualShape);
  MomentOfArea = blkdiag(PolarMomentOfArea, PlanarMomentOfArea);
  YoungsModulus = 0.001 * 1e9;
  ShearModulus  = shearmodulus(YoungsModulus, 1 / 4);

  Density = 950;
  HookeanMatrix = blkdiag( ...
      diag([ ShearModulus  , YoungsModulus , YoungsModulus ]) .* MomentOfArea ...
    , diag([ YoungsModulus , ShearModulus  , ShearModulus  ]) .* CrossSectionArea ...
  );
  DampingMatrix = zeros(6, 6);
  SpatialInertiaMatrix = blkdiag( ...
      Density .* MomentOfArea ...
    , Density .* CrossSectionArea .* eye(3, 3) ...
  );
  body2.Joint = Rod( ...
      sprintf('PoolNoodle_%d', is) ...
    , 'AllowedStrain', AllowedStrain ...
    , 'DampingMatrix', DampingMatrix ...
    , 'HookeanMatrix', HookeanMatrix ...
    , 'Length', 1.60 ...
    , 'BasisFunction', BasisFunction ...
    , 'SpatialInertiaMatrix', SpatialInertiaMatrix ...
  );
  addBody(rbt, body2, pbody);
  
  pbody = body2;
  
end

rbt.Gravity = [ 0.0 ; 0.0 ; 0.0 ];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
