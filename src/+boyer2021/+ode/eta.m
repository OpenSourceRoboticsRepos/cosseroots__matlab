function detads = eta(rod, s, x, p)%#codegen
%% ETA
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
%   DETADS                  Description of argument DETADS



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

% ETA(ROD, S, X, P)
narginchk(4, 4);

% ETA(___)
% DETAS = ETA(___)
nargoutchk(0, 1);



%% Algorithm

% Number of generalized coordinates to extract QE, QEDOT, QEDDOT from X
nqe = rod.NQe;

% Unpack state vector into separate variables
[~, etas] = unbundle(x, 4 + 3, 6);

% Split ODE parameters into separate variables
[~, qe, qedot] = unbundle(p, [6, 6], nqe, nqe);

% Calculate strains from generalized coordinates at current path coordinate
[xi, xidot] = boyer2021.kinematics.strains(rod, s, qe, qedot);

% Pre-calculate adjoint matrices
adxi = boyer2021.ady(xi);

% Change of state
detads = -adxi * etas + ...
    + xidot;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.

