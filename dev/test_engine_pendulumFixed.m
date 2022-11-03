function test_engine_pendulumFixed(nb)
%% TEST_ENGINE_PENDULUMFIXED



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-11-01
% Changelog:
%   2022-11-01
%       * Initial release



%% Parse Arguments

% TEST_ENGINE_PENDULUMFIXED()
% TEST_ENGINE_PENDULUMFIXED(NB)
narginchk(0, 1);

% TEST_ENGINE_PENDULUMFIXED()
if nargin < 1 || isempty(nb)
  nb = 2;
end



%% Initialization

rbt = SMMSFactory.NPendulum(nb);
rbt.Gravity = [ 0.0 ; 0.0 ; -1.0 ];

engine = SimulationEngine();
engine.Solver = NewmarkBetaSolver();
engine.StepSize = 20 * 1e-3;
engine.TimeSpan = [ 0 , 5 ];

engine.Solver.PredictorCorrector = VectorSpacePredictorCorrector();
engine.Solver.Beta  = 1 / 4;
engine.Solver.Gamma = 1 / 2;

% Set callback for external forces
engine.Environment = SimpleEnvironment('Callback', @bodyForces);

q0     = configurationHome(rbt);
q0dot  = zeros(rbt.VelocityNumber, 1);
q0ddot = zeros(rbt.VelocityNumber, 1);



%% Simulate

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

[T, eta] = forwardRNEA(rbt, q, qdot);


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
  fbdy = lerp(fmax, zeros(6, 1), tactive);
  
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
