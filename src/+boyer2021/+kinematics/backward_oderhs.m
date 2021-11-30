function dxds = backward_oderhs(rod, s, x, p)
%% BACKWARD_ODERHS Right-hand side of the path-backward ODE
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

% BACKWARD_ODERHS(ROD, S, X, P)
narginchk(4, 4);

% BACKWARD_ODERHS(___)
% DXDS = BACKWARD_ODERHS(___)
nargoutchk(0, 5);



%% Do your code magic here

% Number of generalized coordinates to extract Q, QDOT, QDDOT from X
nq = rod.NQ;

% Unpack state vector into separate variables
[Qs, rs, etas, etasdot, Ls] = unbundle(x, 4, 3, 6, 6, 6);
Rs = quat2rotm(Qs);

% Split ODE parameters into separate variables
[M, q, qdot, qddot] = unbundle(p, [6, 6], nq, nq, nq);

% Calculate strains from generalized coordinates at current path coordinate
[xi, xidot, xiddot] = boyer2021.kinematics.strains(rod, s, q, qdot, qddot);

% Split strains into angular and linear strains
[K, G] = unbundle(xi, 3, 3);

% Evaluate basis functions
phi = rod.Basis(rod, s);

% Calculate quaternion multiplication matrix of angular strain
[~, A] = quatmat([0;K]);

% Change of state
dxds = rod.L * [
  1.0 / 2.0 * A * Qs ; ...
  Rs * G ; ...
  -boyer2021.ady(xi) * etas + ...
    + xidot ; ...
  -boyer2021.ady(xi) * etasdot + ...
    - boyer2021.ady(xidot) * etas + ...
    + xiddot ; ...
  transpose(boyer2021.ady(xi)) * Ls + ...
    + M * etasdot + ...
    - transpose(boyer2021.ady(etas)) * M * etas + ...
    + rod.FBar(s, Qs, rs, etas, etasdot) ; ... % CHANGED PAPER: subtraction to addition
                                               % ADDED PAPER: transformation from global to local frame
  -transpose(rod.B * phi) * Ls ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
