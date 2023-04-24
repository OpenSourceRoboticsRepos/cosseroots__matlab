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
function [res, jac] = funIkGoal(rbt, qe, vq, Ttcp)
  % Calculate forward tangent RNEA
  [T_, ~, ~, vT_, ~, ~] = tangentForwardRNEA(rbt, qe, [], [], vq, [], []);

  % Change in transformation from desired to current end effector position
  dConf = tformmul(tform2inv(T_(:,:,end)), Ttcp);
  % Increment between desired and actual pose
  res = skew2vec(dConf);

  % Jacobian of the twists (note the minus sign because the error above is
  % T_{i}^{-1} * T_{d} so it is somewhat similar to "desired - actual"
  % thus the Jacobian of this function is "-jac(actual)"
  jac = -vT_(:,:,end);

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
% Default variation: unit joint twists
vq = eye(numel(qe0));

% Find the minimum
qe = fsolve( ...
    @(qe_) funIkGoal(obj, qe_, vq, T) ...
  , qe0 ...
  , fopts ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
