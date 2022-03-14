function m = mass(rod, t, y, p)%#codegen
%% MASS
%
% Inputs:
%
%   ROD                     Description of argument ROD
% 
%   T                       Description of argument T
% 
%   Y                       Description of argument Y
% 
%   P                       Description of argument P
%
% Outputs:
%
%   M                       Description of argument M



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-14
% Changelog:
%   2022-03-14
%       * Add passing of time to underlying kinematics/dynamics algorithms
%   2022-03-11
%       * Initial release



%% Parse arguments

% MASS(ROD, T, Y, P)
narginchk(4, 4);

% MASS(___)
% M = MASS(___)
nargoutchk(0, 1);



%% Algorithm

% Number of states of positions
nqe = rod.NQe;
% Number of position states
nx    = 4 + 3 + nqe;
% Number of velocity states
nxdot = 3 + 3 + nqe;

% Split state into position and velocity components
[x, xdot] = unbundle(y, nx, nxdot);

% Position of reference frame and generalized strain parameters
[Q0, r0, qe]  = unbundle(x, 4, 3, nqe);
g0 = tform(Q0, r0);

% Twist of reference frame and generalized strain rates
[eta0, qedot] = unbundle(xdot, 6, nqe);

% Split parameter vector into external forces and generalized accutation forces
[F1, Qad] = unbundle(p, 6, -1);

% Call the inverse NE algorithm to calculate the system's mass matrix
[~, ~, m_] = cosseroots.dynamics.lagrangian(rod, t, g0, qe, eta0, qedot, F1);

% Mass matrix padded with integrator chain
m = blkdiag(eye(nx, nx), m_);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
