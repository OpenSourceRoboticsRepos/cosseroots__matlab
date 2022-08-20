function [un, udotn, uddotn] = nwmrkcorrect(up, udotp, uddotp, inck, options)
%% NWMRKCORRECT Calculate corrected solutions in Newmark-Beta scheme
%
% [UN, UDOTN, UDDOTN] = NWMRKCORRECT(UP, UDOTP, UDDOTP, INCK, OPTIONS) perform
% correction of the predicted positions UP, velocities UDOTP, and accelerations
% UDDOTP by the increment DU to calculate the corrected positions UN, velocities
% UDOTN, and accelerations UDDOTN at the next time step.
%
% Inputs:
%
%   UP                      Nx1 array of predicted positions at time
%                           $t_{k + 1}$.
%
%   UDOTP                   Nx1 array of predicted velocities at time
%                           $t_{k + 1}$.
%
%   UDDOTP                  Nx1 array of predicted accelerations at time
%                           $t_{k + 1}$.
%
%   INCK                    6x1 array of Newmark-Beta correction updates at time
%                           $t_{k + 1}$
%
%   OPTIONS                 Structure of Newmark-Beta integrator parameters.
%
% Outputs:
%
%   UN                      Nx1 array of corrected positions at time
%                           $t_{k + 1}$.
%
%   UDOTN                   Nx1 array of corrected velocities at time
%                           $t_{k + 1}$.
%
%   UDDOTN                  Nx1 array of corrected accelerations at time
%                           $t_{k + 1}$.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-20
% Changelog:
%   2022-08-20
%     * Replace `ODEGET` by `OPTSGET`
%   2022-04-07
%     * Rename argument `INCN` to `INCK` indicating the increment at the `K`-th
%     step
%     * Rename argument `DU` to `INCN`
%   2022-03-01
%       * Update H1 documentation
%       * Code syntax updates
%   2022-02-28
%       * Syntax adjustments for better readability
%       * Unify function names of Newmark-Beta integrator pack
%   2022-02-25
%       * Initial release



%% Parse arguments

% NWMRKCORRECT(UP, UDOTP, UDDOTP, INCK, OPTIONS)
narginchk(5, 5);

% [UN, UDOTN, UDDOTN] = NWMRKCORRECT(___)
nargoutchk(3, 3);



%% Algorithm

% Extract parametrization of Newmark-Beta scheme from options structure
b = optsget(options, 'Beta',     1 / 6,    'fast');
g = optsget(options, 'Gamma',    1 / 2,    'fast');
h = optsget(options, 'StepSize', 5 * 1e-3, 'fast');

% Corrected solutions: positions, velocities, and accelerations
un     = up     + b * h * h * inck;
udotn  = udotp  +     g * h * inck;
uddotn = uddotp +             inck;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
