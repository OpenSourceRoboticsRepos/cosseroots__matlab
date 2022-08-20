function [u_n, udot_n, uddot_n, output] = nwmrkfsolve(fun, t, u, udot, uddot, options)
%% NWMRKFSOLVE Newmark-Step using FSOLVE
%
% Inputs:
%
%   FUN                     Function handle to calculate the dynamics residual
%                           as a function F(T, U, UDOT, UDDOT, STEP, OPTIONS).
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
%   OUTPUT                  Description of argument OUTPUT



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-20
% Changelog:
%   2022-08-20
%       * Replace `NWMRKGET` with `OPTSGET`
%   2022-08-12
%       * Add tic/toc support for each time step
%   2022-07-22
%       * Fix incorrect initial value for `FSOLVE`
%   2022-04-22
%       * Make sure the final step obtained from `FSOLVE` is correctly scaled
%       when calculating the corrected solution returned by `NWMRKFSOLVE`
%   2022-04-07
%       * Use function `NWMRKINCSCALE` to scale increment depending on the
%       integrator's operation mode
%   2022-03-14
%       * Change calling syntax of residual function and replace passing current
%       and previous states by passing current states and solution update step
%       * Change of internal variable names
%   2022-03-07
%       * Initial release as stand-alone function using FSOLVE for finding the
%       residual-minimizing state



%% Parse arguments

% NWMRKFSOLVE(FUN, T, U, UDOT, UDDOT, OPTIONS)
narginchk(6, 6);

% [U_N, UDOT_N, UDDOT_N, OUTPUT] = NWMRKFSOLVE(___)
nargoutchk(4, 4);



%% Algorithm

% Get function callbacks for prediction and correction functions
fcn_correct = optsget(options, 'CorrectFcn', @nwmrkcorrect, 'fast');
fcn_predict = optsget(options, 'PredictFcn', @nwmrkpredict, 'fast');

% Predict solutions at next time step
[u_p, udot_p, uddot_p] = fcn_predict(u, udot, uddot, options);

% Get user-defined options
% fopts = optsget(options, 'FSolveOptions', {}, 'fast');
% fopts = optimoptions(optimoptions('fsolve', 'Algorithm', 'levenberg-marquardt'), fopts{:});
fopts = fsolve_options(options);

% Start timer
tstart = tic();

% Find the optimal step
[incx, fval, exitflag, output, jacobian] = fsolve( ...
    @(k_step) fsolvefcn( ...
        fun ...
      , t ...
      , u_p, udot_p, uddot_p ...
      , nwmrkincscale(k_step, options) ...
      , options ...
    ) ...
  , uddot_p ...
  , fopts ...
);

% Stop timer
telt = toc(tstart);

% Final step size must be scaled depending on acceleration or position mode
incx = nwmrkincscale(incx, options);

% Calculate corrected solutions i.e., take into account the step of the
% previous Newton-Raphson loop
[u_n, udot_n, uddot_n] = fcn_correct(u_p, udot_p, uddot_p, incx, options);

% Output structure
output = struct( ...
  ... % FSolve output
    'algorithm', output ...
  ... % Exit flag at end of Newton-Raphson loop
  , 'exitflag', exitflag ...
  ... % Function value at end / final residual
  , 'fval', fval ...
  ... % Number of iterations
  , 'iterations', output.iterations ...
  ... % Jacobian at end / final residual
  , 'jacobian', jacobian ...
  ... % Final step size
  , 'stepsize', incx ...
  ... % Elapsed time
  , 'telapsed', telt ...
);


end


function foptions = fsolve_options(options)
%% FSOLVE_OPTIONS



%% Parse arguments

% FSOLVE_OPTIONS(OPTIONS)
narginchk(1, 1);

% FSOLVE_OPTIONS(___)
% OPTS = FSOLVE_OPTIONS(___)
nargoutchk(0, 1);



%% Algorithm

foptions = optimoptions( ...
    'fsolve' ...
  , 'Algorithm', 'levenberg-marquardt' ...
);

% Store user options here
useroptions = cell(1, 0);
for p = transpose(properties(foptions))
  v = optsget(options, p{1}, [], 'fast');
  if ~isempty(v)
    useroptions = [ useroptions , p{1}, v ];
  end
end

% Merge user options
if ~isempty(useroptions)
  foptions = optimoptions(foptions, useroptions{:});
end


end


function [res, jac] = fsolvefcn(fun, t, u_n, udot_n, uddot_n, inck, options)
%% FSOLVEFCN



%% Parse arguments

% FSOLVEFCN(FUN, T, UN, UDOTN, UDDOTN, INCK, OPTIONS)
narginchk(7, 7);

% FSOLVEFCN(___)
% F = FSOLVEFCN(___)
% [F, J] = FSOLVEFCN(___)
nargoutchk(0, 2);



%% Algrithm

% Get function callbacks for prediction and correction functions
fcn_correct = optsget(options, 'CorrectFcn', @nwmrkcorrect, 'fast');

% Calculate corrected solutions i.e., take into account the step of the
% previous Newton-Raphson loop
[u_nk, udot_nk, uddot_nk] = fcn_correct(u_n, udot_n, uddot_n, inck, options);


% FSOLVEFCN(___)
% F = FSOLVEFCN(___)
if nargout < 2
  % Solve residual for the new estimate
  res = fun(t, u_nk, udot_nk, uddot_nk, inck);
  
% [F, J] = FSOLVEFCN(___)
else
  % Solve residual and Jacobian for the new estimate
  [res, jac] = fun(t, u_nk, udot_nk, uddot_nk, inck);
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
