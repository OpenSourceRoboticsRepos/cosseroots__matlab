function qe = inverseKinematics(obj, T, qe0, options)
%% INVERSEKINEMATICS
%
% QINV = INVERSEKINEMATICS(ROBOT, TTCP)
%
% QINV = INVERSEKINEMATICS(ROBOT, TTCP, QGUESS)
%
% QINV = INVERSEKINEMATICS(___, OPTIONS)



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>



%% Parse arguments

% QINV = INVERSEKINEMATICS(ROBOT, TTCP)
% QINV = INVERSEKINEMATICS(ROBOT, TTCP, QGUESS)
% QINV = INVERSEKINEMATICS(ROBOT, TTCP, QGUESS, OPTIONS)
narginchk(2, 4);

% INVERSEKINEMATICS(___)
% QINV = INVERSEKINEMATICS(___)
nargoutchk(0, 1);

% INVERSEKINEMATICS(OBJ, T)
if nargin < 3 || isempty(qe0)
  % Get initial guess for joint coordinates
  qe0 = configurationHome(obj);

end

% INVERSEKINEMATICS(OBJ, T, QEGUESS)
if nargin < 4 || isempty(options)
  options = struct();
end
options = struct2nvpairs(options);



%% Algorithm

% Residual target function of the inverse kinematics Jacobian
function [res, jac] = funIkGoal(rbt, q, qdot, qddot, vq, vqdot, vqddot, Td)
  % Calculate forward tangent RNEA
  [Ttcp, ~, ~, vZtcp, ~, ~] = smms.algorithms.tangentForwardRNEA(rbt, q, qdot, qddot, vq, vqdot, vqddot);

  % Change in transformation from desired to current end effector position
  vTcs = tformmul(tform2inv(Ttcp), Td);
  % Increment between desired and actual pose
  res = skew2vec(vTcs - eye(4, 4));

  % Jacobian of the twists (note the minus sign because the error above is
  % T_{i}^{-1} * T_{d} so it is somewhat similar to "desired - actual"
  % thus the Jacobian of this function is "-jac(actual)"
  jac = -skew2vec( ...
      pagemult( ...
          vec2skew(vZtcp) ...
        , vTcs ...
      ) ...
    );

end

% Options for `FMINCON`
fopts = optimoptions( ...
    'fsolve' ...
  , 'Algorithm'               , 'levenberg-marquardt' ...
  , 'Display'                 , 'off' ...
  , 'FunctionTolerance'       , 1e-12 ...
  , 'MaxIterations'           , 50 ...
  , 'OptimalityTolerance'     , 1e-12 ...
  , 'SpecifyObjectiveGradient', true ...
  , 'StepTolerance'           , 1e-12 ...
  , options{:} ...
);

% Number of...
np = obj.PositionNumber;
nv = obj.VelocityNumber;
nd = np;

% Additional variables
qdot   = zeros(nv, 1);
qddot  = zeros(nv, 1);
vq     = eye(np, nd);
vqdot  = zeros(nv, nd);
vqddot = zeros(nv, nd);

% Find the minimum
qe = fsolve( ...
    @(qe_) funIkGoal(obj, qe_, qdot, qddot, vq, vqdot, vqddot, T) ...
  , qe0 ...
  , fopts ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
