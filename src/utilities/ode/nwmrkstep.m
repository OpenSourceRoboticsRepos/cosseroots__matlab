function [u_n, udot_n, uddot_n, exitflag] = nwmrkstep(fun, t, u, udot, uddot, options)
%% NWMRKSTEP
%
% [UN, UDOTN, UDDOTN, EXITFLAG] = NWMRKSTEP(FUN, T, U, UDOT, UDOT, UDDOT,
% OPTIONS)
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
%   U_N                     Description of argument U_N
% 
%   UDOT_N                  Description of argument UDOT_N
% 
%   UDDOT_N                 Description of argument UDDOT_N
% 
%   EXITFLAG                Description of argument EXITFLAG



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-28
% Changelog:
%   2022-02-28
%       * Unify function names of Newmark-Beta integrator pack
%   2022-02-25
%       * Initial release



%% Parse arguments

% NWMRKSTEP(FUN, T, U, UDOT, UDOT, UDDOT, OPTIONS)
narginchk(6, 6);

% [UN, UDOTN, UDDOTN, EXITFLAG] = NWMRKSTEP(___)
nargoutchk(4, 4);



%% Algorithm

% Predict solutions at next time step
[u_n, udot_n, uddot_n] = nwmrkpredict(u, udot, uddot, options);

% First Newton-Raphson step is going to be zero
step_uddot = 0 .* uddot_n;

% Variables of Newton-Raphson solver
converged = false;
kiter = 0;

% As long as Newton-Raphson has not converged
while ~converged
  % Increase loop counter
  kiter = kiter + 1;
  
  % Calculate corrected solutions i.e., take into account the step of the
  % previous Newton-Raphson loop
  [u_nk, udot_nk, uddot_nk] = nwmrkcorrect(t, u_n, udot_n, uddot_n, step_uddot, options);
  
  % Solve residual and Jacobian for the new estimate
  [res, jac] = feval(fun, t, u_nk, udot_nk, uddot_nk, u_n, udot_n, uddot_n, options);
  
  % Calculate step of residual
  step_uddot = - jac \ res;
  
  % Check if converged
  [converged, exitflag] = is_converged(kiter, res, step_uddot, jac, options);
  
  % Newton shift candidate to current value
  u_n     = u_nk;
  udot_n  = udot_nk;
  uddot_n = uddot_nk;
  
end


end


function [tf, flag] = is_converged(kiter, res, step, jac, options)
%% IS_CONVERGED



tf = false;
flag = [];

if norm(res) <= options.FunctionTolerance
  tf = true;
  flag = 1;
  
elseif norm(step) <= options.StepTolerance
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
