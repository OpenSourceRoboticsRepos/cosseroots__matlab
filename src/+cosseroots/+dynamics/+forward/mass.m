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
% Date: 2022-05-02
% Changelog:
%   2022-05-02
%       * Update function signature to accept new COSSEROOTS.STATE structures
%       make function interface cleaner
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

% Number of states of elastic coordinates
nqe = rod.NQe;

% Split ODE state into its position and velocity components
[g0, qe, eta0, qedot] = unbundle(y, 7, nqe, 6, nqe);

% Create state structures for kinematic and joint variables
xk = cosseroots.state.kinematics(g0, eta0);
xe = cosseroots.state.joint(qe, qedot);

% Call the inverse NE algorithm to calculate the system's mass matrix
[~, ~, m_] = cosseroots.dynamics.lagrangian(rod, t, xk, xe, p.F1);

% Mass matrix padded with integrator chain
m = blkdiag(eye(7 + nqe), m_);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
