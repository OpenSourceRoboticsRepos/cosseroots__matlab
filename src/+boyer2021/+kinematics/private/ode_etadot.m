function detadotds = ode_etadot(rod, s, x, p)%#codegen
%% ODE_ETADOT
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
% Date: 2021-12-13
% Changelog:
%   2021-12-13
%       * Initial release



%% Parse arguments

% ODE_ETADOT(ROD, S, X, P)
narginchk(4, 4);

% ODE_ETADOT(___)
% DETADTDS = ODE_ETADOT(___)
nargoutchk(0, 1);



%% Algorithm

% Number of generalized coordinates to extract Q, QDOT, QDDOT from X
nq = rod.NQ;

% Unpack state vector into separate variables
[~, etas, etasdot] = unbundle(x, 4 + 3, 6, 6);

% Split ODE parameters into separate variables
[~, q, qdot, qddot] = unbundle(p, [6, 6], nq, nq, nq);

% Calculate strains from generalized coordinates at current path coordinate
[xi, xidot, xiddot] = boyer2021.kinematics.strains(rod, s, q, qdot, qddot);

% Pre-calculate adjoint matrices
adxi    = boyer2021.ady(xi);
adxidot = boyer2021.ady(xidot);

% Change of state
detadotds = -adxi * etasdot + ...
    - adxidot * etas + ...
    + xiddot;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.

