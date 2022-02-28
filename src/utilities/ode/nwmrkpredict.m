function [up, udotp, uddotp] = nwmrkpredict(u, udot, uddot, options)
%% NWMRKPREDICT Predict solutions at next time step of Newmark-Beta scheme
%
% [UP, UDOTP, UDDOTP] = NWMRKPREDICT(U, UDOT, UDDOT, OPTIONS) predicts next
% solutions in positions UP, velocities UDOTP, and accelerations UDDOTP at time
% T_{k + 1} given current solutions in positions U, velocities UDOT, and
% accelerations UDDOT at time T_{k}
%
% Inputs:
%
%   U                       Nx1 array of positions at time t_k.
%
%   UDOT                    Nx1 array of velocities at time t_k.
%
%   UDDOT                   Nx1 array of accelerations at time t_k.
%
%   OPTIONS                 Structure of Newmark-Beta integrator parameters.
%
% Outputs:
%
%   UP                      Nx1 array of positions at time t_{k + 1}.
%
%   UDOTP                   Nx1 array of velocities at time t_{k + 1}.
%
%   UDDOTP                  Nx1 array of accelerations at time t_{k + 1}.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-28
% Changelog:
%   2022-02-28
%       * Unify function names of Newmark-Beta integrator pack
%   2022-02-25
%       * Initial release



%% Parse arguments

% NWMRKPREDICT(U, UDOT, UDDOT, OPTIONS)
narginchk(4, 4);

% [UP, UDOTP, UDDOTP] = NWMRKPREDICT(___)
nargoutchk(3, 3);



%% Algorithm

% Predicted new acceleration
uddotp = 0 .* uddot;

% Calculate new solutions by calling Newmark-Beta's interpolating scheme
[up, udotp, uddotp] = nwmrkinterp(u, udot, uddot, uddotp, options);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
