function dxds = reconstruction_oderhs(rod, s, x, p)
%% RECONSTRUCTION_ODERHS Right-hand side of the path-forward ODE
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   S                   Description of argument S
%
%   X                   Description of argument X
%
%   P                   Description of argument P
%
% Outputs:
%
%   DX_DS               Description of argument DX_DS



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2021-11-30
% Changelog:
%   2021-11-30
%       * Update to new order of arguments
%       * Update to common syntax and replace tuple `(Q0, R0)` with `G0`
%   2021-11-12
%       * Use `QUATMAT` instead of `QUATMUL` to calculate change of rate of
%       quaternion
%   2021-11-05
%       * Move into package `boyer2021.kinematics`
%   2021-10-07
%       * Initial release



%% Parse arguments

% RECONSTRUCTION_ODERHS(ROD, S, X, P)
narginchk(4, 4);

% RECONSTRUCTION_ODERHS(___)
% DXDS = RECONSTRUCTION_ODERHS(___)
nargoutchk(0, 5);



%% Do your code magic here

% Number of generalized coordinates to extract Q, QDOT, QDDOT from X
nq = rod.NQ;

% Unpack state vector into separate variables
[gs, etas] = unbundle(x, 4 + 3, 6);
[Qs, rs] = unbundle(gs, 4, 3);
Rs = quat2rotm(Qs);

% Split ODE parameters into separate variables
[~, q, qdot] = unbundle(p, [6, 6], nq, nq);

% Calculate strains from generalized coordinates at current path coordinate
[xi, xidot] = boyer2021.kinematics.strains(rod, s, q, qdot);

% Split strains into angular and linear strains
[K, G] = unbundle(xi, 3, 3);

% Calculate quaternion multiplication matrix of angular strain
[~, A] = quatmat([0;K]);

% Change of state
dxds = rod.L * [ ...
  1.0 / 2.0 * A * Qs ; ...
  Rs * G ; ...
  -boyer2021.ady(xi) * etas + ...
    + xidot ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
