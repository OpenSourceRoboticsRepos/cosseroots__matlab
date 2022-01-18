function dqds = ode_q(rod, s, x, p)%#codegen
%% ODE_Q
%
% Inputs:
%
%   ROD                     Description of argument ROD
% 
%   S                       Description of argument S
% 
%   X                       Description of argument X
% 
%   P                       Description of argument P
%
% Outputs:
%
%   DGDS                    Description of argument DGDS



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-01-18
% Changelog:
%   2022-01-18
%       * Initial release



%% Parse arguments

% ODE_Q(ROD, S, X, P)
narginchk(4, 4);

% ODE_Q(___)
% DGDS = ODE_Q(___)
nargoutchk(0, 1);



%% Algorithm

% Number of generalized coordinates to extract QE, QEDOT, QEDDOT from X
nqe = rod.NQe;

% Unpack state vector into separate variables
Qs = unbundle(x, 4);

% Split ODE parameters into separate variables
[~, qe] = unbundle(p, [6, 6], nqe);

% Calculate strains from generalized coordinates at current path coordinate
xi = boyer2021.kinematics.strains(rod, s, qe);

% Extract angular strains
K = unbundle(xi, 3);

% Calculate quaternion multiplication matrix of angular strain
[~, A] = quatmat([0 ; K]);

% Change of state
dqds = 1.0 / 2.0 * A * Qs;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.

