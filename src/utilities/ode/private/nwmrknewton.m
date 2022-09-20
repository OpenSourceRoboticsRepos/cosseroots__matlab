function [u_n, udot_n, uddot_n, output] = nwmrknewton(fun, t, u, udot, uddot, options)
%% NWMRKNEWTON Newmark-step using Newton-Raphson
%
% Inputs:
%
%   FUN                     Function handle to calculate the dynamics residual
%                           as a function F(T, U, UDOT, UDDOT, INCK).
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
% Date: 2022-08-21
% Changelog:
%   2022-08-21
%       * Change initial value of iteration counter to not require
%       post-processing and to foster correct handling of loop termination
%   2022-08-20
%       * Replace `NWMRKGET` by `OPTSGET`
%   2022-08-12
%       * Add tic/toc support for each time step
%   2022-08-11
%       * Make output `OUTPUT` optional
%       * Move `IS_CONVERGED` into own private function `NWMRKCONVERGED`
%   2022-08-10
%       * Change post-processing of iterations counter. Now, it will return the
%       correct number of iterations and not one too many
%   2022-04-07
%       * Use function `NWMRKINCSCALE` to scale increment depending on the
%       integrator's operation mode
%   2022-03-14
%       * Change calling syntax of residual function and replace passing current
%       and previous states by passing current states and solution update step
%   2022-03-07
%       * Initial release as stand-alone function using Newton-Raphson for
%       finding the residual-minimizing state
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

% NWMRKNEWTON(FUN, T, U, UDOT, UDDOT, OPTIONS)
narginchk(6, 6);

% [U_N, UDOT_N, UDDOT_N] = NWMRKNEWTON(___)
% [U_N, UDOT_N, UDDOT_N, OUTPUT] = NWMRKNEWTON(___)
nargoutchk(3, 4);



%% Algorithm

% Get function callbacks for prediction and correction functions
fcn_correct = optsget(options, 'CorrectFcn', @nwmrkcorrect, 'fast');
fcn_predict = optsget(options, 'PredictFcn', @nwmrkpredict, 'fast');

% Variables of Newton-Raphson solver
converged = false;
iteration = -1;

% Predict solutions at next time step
[u_n, udot_n, uddot_n] = fcn_predict(u, udot, uddot, options);
% First step is zero
inck = 0 .* uddot_n;

% Start a timer
tstart = tic();

% As long as Newton-Raphson has not converged
while ~converged
  % Increase loop counter
  iteration = iteration + 1;
  
  % Calculate corrected solutions i.e., take into account the step of the
  % previous Newton-Raphson loop
  [u_nk, udot_nk, uddot_nk] = fcn_correct(u_n, udot_n, uddot_n, inck, options);
  
  % Solve residual and Jacobian for the new estimate
  [fval, jac] = fun(t, u_nk, udot_nk, uddot_nk, inck);
  
  % Calculate step of residual
%   inck = nwmrkincscale( -jac \ fval, options);
  inck = nwmrkincscale(-lsqminnorm(jac, fval), options);
  
  % Check if converged
  [converged, exitflag] = nwmrkconverged(iteration, fval, inck, jac, options);
  
  % Newton shift candidate to current value
  u_n     = u_nk;
  udot_n  = udot_nk;
  uddot_n = uddot_nk;
  
end

% Stop timer
telt = toc(tstart);

% Output structure
output = struct( ...
  ... % Additional outputs from algorithm
    'algorithm', struct() ...
  ... % Exit flag at end of Newton-Raphson loop
  , 'exitflag', exitflag ...
  ... % Function value at end / final residual
  , 'fval', fval ...
  ... % Number of iterations
  , 'iterations', iteration ...
  ... % Jacobian at end / final residual
  , 'jacobian', jac ...
  ... % Final step size
  , 'stepsize', inck ...
  ... % Elapsed time
  , 'telapsed', telt ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
