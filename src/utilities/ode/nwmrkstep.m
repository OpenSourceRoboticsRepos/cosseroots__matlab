function [u_n, udot_n, uddot_n, output] = nwmrkstep(fun, t, u, udot, uddot, options)
%% NWMRKSTEP Perform a single Newmark-Beta time step
%
% [UN, UDOTN, UDDOTN] = NWMRKSTEP(FUN, T, U, UDOT, UDDOT, OPTIONS) performs a
% single Newmark-Beta time integration step at time T given positions U,
% velocities UDOT, and accelerations UDDOT.
%
% [UN, UDOTN, UDDOTN, OUTPUT] = NWMRKSTEP(___) also returns an output structure
% with additional information about the Newmark step.
%
% Inputs:
%
%   FUN                     Description of argument FUN
% 
%   T                       Description of argument T
% 
%   U                       Description of argument U
% 
%   UDOT                    Description of argument UDOT
% 
%   UDDOT                   Description of argument UDDOT
% 
%   OPTIONS                 Description of argument OPTIONS
%
% Outputs:
%
%   U_N                     Px1 array of generalized positions at next time step
%                           T_{K + 1} = T + H.
% 
%   UDOT_N                  Vx1 array of generalized velocities at next time
%                           step T_{K + 1} = T + H.
% 
%   UDDOT_N                 Ax1 array of generalized accelerations at next time
%                           step T_{K + 1} = T + H.
% 
%   OUTPUT                  Structure with additional information about the
%                           performance of the underlying Newton-Raphson loop.
%
% See also:
%   NWMRKINT



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-06
% Changelog:
%   2022-03-06
%       * Change checking of function and step tolerances using infinity-norm
%       rather than 2-norm
%   2022-03-05
%       * Change initial value of iterations to 0 (zero)
%   2022-03-01
%       * Update H1 documentation
%   2022-02-28
%       * Add `OUTPUT` output argument
%       * Introduce of use custom prediction and correction functions in
%       Newton-Raphson loop
%       * Unify function names of Newmark-Beta integrator pack
%   2022-02-25
%       * Initial release



%% Parse arguments

% NWMRKSTEP(FUN, T, U, UDOT, UDOT, UDDOT, OPTIONS)
narginchk(6, 6);

% [UN, UDOTN, UDDOTN] = NWMRKSTEP(___)
% [UN, UDOTN, UDDOTN, OUTPUT] = NWMRKSTEP(___)
nargoutchk(3, 4);



%% Algorithm

% Get function callbacks for prediction and correction functions
fcn_correct = nwmrkget(options, 'CorrectFcn', @nwmrkcorrect, 'fast');
fcn_predict = nwmrkget(options, 'PredictFcn', @nwmrkpredict, 'fast');

% Variables of Newton-Raphson solver
converged = false;
iteration = 0;

% Predict solutions at next time step
[u_n, udot_n, uddot_n] = fcn_predict(u, udot, uddot, options);
% First step is zero
step_uddot = 0 .* uddot_n;

% As long as Newton-Raphson has not converged
while ~converged
  % Increase loop counter
  iteration = iteration + 1;
  
  % Calculate corrected solutions i.e., take into account the step of the
  % previous Newton-Raphson loop
  [u_nk, udot_nk, uddot_nk] = fcn_correct(u_n, udot_n, uddot_n, step_uddot, options);
  
  % Solve residual and Jacobian for the new estimate
  [res, jac] = fun(t, u_nk, udot_nk, uddot_nk, u_n, udot_n, uddot_n, options);
  
  % Calculate step of residual
  step_uddot = - jac \ res;
  
  % Check if converged
  [converged, exitflag] = is_converged(iteration, res, step_uddot, jac, options);
  
  % Newton shift candidate to current value
  u_n     = u_nk;
  udot_n  = udot_nk;
  uddot_n = uddot_nk;
  
end

% Output structure
output = struct( ...
  ... % Exit flag at end of Newton-Raphson loop
    'exitflag', exitflag ...
  ... % Function value at end / final residual
  , 'fval', res ...
  ... % Number of iterations
  , 'iterations', iteration ...
  ... % Final step size
  , 'stepsize', step_uddot ...
);


end


function [tf, flag] = is_converged(kiter, res, step, jac, options)
%% IS_CONVERGED



tf = false;
flag = [];

if norm(res, Inf) <= options.FunctionTolerance
  tf = true;
  flag = 1;
  
elseif norm(step, Inf) <= options.StepTolerance
  tf = true;
  flag = 2;
  
elseif kiter >= options.MaxIterations
  tf = true;
  flag = 3;
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
