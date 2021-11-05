function dx_ds = forward_oderhs(rod, s, x, p)
%% FORWARD_ODERHS Right-hand side of the path-forward ODE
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
% Date: 2021-11-05
% Changelog:
%   2021-11-05
%       * Move into package `boyer2021.kinematics`
%   2021-10-07
%       * Initial release



%% Parse arguments

% FORWARD_ODERHS(ROD, S, X, P)
narginchk(4, 4);

% FORWARD_ODERHS(___)
% DXDS = FORWARD_ODERHS(___)
nargoutchk(0, 5);



%% Do your code magic here

% Unpack state vector into separate variables
[Qs, ~, etas, etasdot] = boyer2021.unpack_xf(x);
Rs = quat2rotm(quatnormalized(Qs));

% Split ODE parameters into separate variables
[~, q, qdot, qddot] = boyer2021.unpack_p(p);

% Calculate strains from generalized coordinates at current path coordinate
[xi, xidot, xiddot] = boyer2021.kinematics.strains(rod, s, q, qdot, qddot);

% Split strains into angular and linear strains
K = xi([1,2,3],1);
G = xi([4,5,6],1);

% Change of state
dx_ds = rod.L * [ ...
  1.0 / 2.0 * quatmul([0; K], Qs) ; ... ...
  Rs * G ; ...
  -boyer2021.ady(xi) * etas + ...
    + xidot ; ...
  -boyer2021.ady(xi) * etasdot + ...
    - boyer2021.ady(xidot) * etas + ...
    + xiddot ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
