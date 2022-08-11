function [tf, flag] = nwmrkconverged(kiter, res, step, jac, options)
%% NWMRKCONVERGED
%
% [TF, FLAG] = NWMRKCONVERGED(KITER, RES, STEP, JAC, OPTIONS)
%
% Inputs:
%
%   KITER                   Description of argument KITER
% 
%   RES                     Description of argument RES
% 
%   STEP                    Description of argument STEP
% 
%   JAC                     Description of argument JAC
% 
%   OPTIONS                 Description of argument OPTIONS
%
% Outputs:
%
%   TF                      Description of argument TF
% 
%   FLAG                    Description of argument FLAG



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-11
% Changelog:
%   2022-08-11
%       * Initial release



%% Parse arguments

% NWMRKCONVERGED(KITER, RES, STEP, JAC, OPTIONS)
narginchk(5, 5);

% [TF, FLAG] = NWMRKCONVERGED(___)
nargoutchk(2, 2);



%% Algorithm

% True/false flag
tf = false;
% Flag why converged
flag = [];

% Residual too small
if norm(res, Inf) <= options.FunctionTolerance
  tf = true;
  flag = 1;

% Step size too small
elseif norm(step, Inf) <= options.StepTolerance
  tf = true;
  flag = 2;

% Number of iterations exceeded
elseif kiter >= options.MaxIterations
  tf = true;
  flag = 3;
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
