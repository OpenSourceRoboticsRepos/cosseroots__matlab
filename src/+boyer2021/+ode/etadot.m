function detadotds = etadot(rod, s, x, p)%#codegen
%% ETADOT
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
%   DETADOTDS               Description of argument DETADOTDS



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-01-20
% Changelog:
%   2022-01-20
%       * Move from `private` directory into its own packgae at `boyer2021.ode`
%   2021-12-14
%       * Rename variables of generalized strains to `QE`, `QEDOT`, `QEDDOT`
%       respectively to reduce ambiguity of variable with conventional
%       generalized coordinates Q or with a quaternion Q
%   2021-12-13
%       * Initial release



%% Parse arguments

% ETADOT(ROD, S, X, P)
narginchk(4, 4);

% ETADOT(___)
% DETADTDS = ETADOT(___)
nargoutchk(0, 1);



%% Algorithm

% Number of generalized coordinates to extract QE, QEDOT, QEDDOT from X
nqe = rod.NQe;

% Unpack state vector into separate variables
[~, etas, etasdot] = unbundle(x, 4 + 3, 6, 6);

% Split ODE parameters into separate variables
[~, qe, qedot, qeddot] = unbundle(p, [6, 6], nqe, nqe, nqe);

% Calculate strains from generalized coordinates at current path coordinate
[xi, xidot, xiddot] = boyer2021.kinematics.strains(rod, s, qe, qedot, qeddot);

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

