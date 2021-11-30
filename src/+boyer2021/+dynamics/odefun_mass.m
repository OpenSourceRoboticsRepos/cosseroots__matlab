function M = odefun_mass(rod, ~, y, ~, F1)
%% ODEFUN_MASS 
%
% M = ODEFUN_MASS(ROD, T, Y, QAD, F1)
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   T                   Description of argument T
%
%   Y                   State vector defined as Y = [ G0 , Q , ETA0 , QDOT ]
%
%   QAD                 Description of argument QAD
%
% Outputs:
%
%   DYDT                Description of argument DYDT



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2021-11-30
% Changelog:
%   2021-11-30
%       * Update to new order of arguments
%       * Update to common syntax and replace tuple `(Q0, R0)` with `G0`
%   2021-11-15
%       * Better structuring and sectioning of code
%   2021-11-12
%       * Initial release



%% Parse arguments

% ODEFUN_MASS(ROD, T, Y, QAD)
narginchk(4, 5);
if nargin < 4 || isempty(F1)
  F1 = zeros(6, 1);
end

% ODEFUN_MASS(___)
% M = ODEFUN_MASS(___)
nargoutchk(0, 1);



%% Calculate mass matrix

% Number of states of positions
nq = rod.NQ;
% Number of position states
nx    = 4 + 3 + nq;
nxdot = 3 + 3 + nq;

% Split state into position and velocity components
[x, xdot] = unbundle(y, nx, nxdot);

% Position of reference frame and generalized strain parameters
[g0, q]  = unbundle(x, 4 + 3, nq);

% Twist of reference frame and generalized strain rates
[eta0, qdot] = unbundle(xdot, 6, nq);

% Call the inverse NE algorithm to calculate the system's mass matrix
[~, ~, Mxdot] = boyer2021.dynamics.ine(rod, g0, q, eta0, qdot, F1);

% Mass matrix padded with integrator chain
M = blkdiag(eye(nx, nx), Mxdot);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
