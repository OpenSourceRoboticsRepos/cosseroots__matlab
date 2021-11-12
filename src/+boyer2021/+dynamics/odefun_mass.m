function M = odefun_mass(rod, ~, y, ~)
%% ODEFUN_MASS 
%
% M = ODEFUN_MASS(ROD, T, Y, QAD)
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   T                   Description of argument T
%
%   Y                   State vector defined as Y = [Q0, R0, Q, ETA0, QDOT]
%
%   QAD                 Description of argument QAD
%
% Outputs:
%
%   DYDT                Description of argument DYDT



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2021-11-15
% Changelog:
%   2021-11-15
%       * Better structuring and sectioning of code
%   2021-11-12
%       * Initial release



%% Parse arguments

% ODEFUN_MASS(ROD, T, Y, QAD)
narginchk(4, 4);

% ODEFUN_MASS(___)
% M = ODEFUN_MASS(___)
nargoutchk(0, 1);



%% Calculate mass matrix

% Number of states of positions
ny = 4 + 3 + rod.NQ;

% Split state into position and velocity components
x = y(1:ny);
xdot = y((ny + 1):end);

% Position of reference frame
g0 = x([1,2,3,4, 5,6,7]);
% r0 = g0([5,6,7]);
% Q0 = g0([1,2,3,4]);
% Position of generalized strain parameters
q = x((7 + 1):end);

% Twist of reference frame
eta0 = xdot([1,2,3,4,5,6]);
% Velocities of generalized strain parameters
qdot = xdot((6 + 1):end);

% Call the inverse NE algorithm to calculate the system's mass matrix
[~, ~, Mx] = boyer2021.dynamics.ine(rod, q, qdot, g0, eta0);

% Mass matrix padded with integrator chain
M = blkdiag(eye(ny, ny), Mx);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
