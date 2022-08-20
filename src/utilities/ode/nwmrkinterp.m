function [un, udotn] = nwmrkinterp(u, udot, uddot, uddotn, options)%#codegen
%% NWMRKINTERP Newmark-Beta interpolation formula
%
% [UN, UDOTN] = NWMRKINTERP(U, UDOT, UDDOT, UDDOTN, OPTIONS) interpolates new
% solutions UN, UDOTN at t_{k + 1} given solutions U, UDOT, UDDOT at current
% time step t_{k} and accelerations UDDOTN at t_{k + 1}.
%
% UN = NWMRKINTERP(__) returns only the Newmark-Beta interpolation of the
% positional solutions.
%
% Inputs:
%
%   U                       Nx1 array of positions at time t_k.
%
%   UDOT                    Nx1 array of velocities at time t_k.
%
%   UDDOT                   Nx1 array of accelerations at time t_k.
%
%   UDDOTN                  Nx1 array of accelerations at time t_{k + 1}.
%
%   OPTIONS                 Structure of Newmark-Beta integrator parameters.
%
% Outputs:
%
%   UN                      Nx1 array of positions at time t_{k + 1}.
%
%   UDOTN                   Nx1 array of velocities at time t_{k + 1}.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-20
% Changelog:
%   2022-08-20
%       * Replace `ODEGET` by `OPTSGET`
%   2022-03-02
%       * Code formatting
%   2022-03-01
%       * Add support for returning only one output argument UN
%   2022-02-28
%       * Unify function names of Newmark-Beta integrator pack
%   2022-02-25
%       * Initial release



%% Parse arguments

% NWMRKINTERP(U, UDOT, UDDOT, UDDOTN, OPTIONS)
narginchk(5, 5);

% NWMRKINTERP(___)
% UN = NWMRKINTERP(___)
% [UN, UDOTN] = NWMRKINTERP(___)
nargoutchk(0, 2);



%% Algorithm

% Extract parametrization of Newmark-Beta scheme from options structure
b = optsget(options, 'Beta'    , 1 / 6   , 'fast');
g = optsget(options, 'Gamma'   , 1 / 2   , 'fast');
h = optsget(options, 'StepSize', 5 * 1e-3, 'fast');
h2 = h * h;

% Interpolated positions
un = u + h * udot + ( 0.5 - b ) * h2 * uddot + ...  % prediction
    + b * h2 * uddotn;                              % correction
% Interpolated velocities
udotn = udot + ( 1 - g ) * h * uddot + ...          % prediction
    + g * h * uddotn;                               % correction


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
