function dgds = ode_g(rod, s, x, p)%#codegen
%% ODE_G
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

% ODE_G(ROD, S, X, P)
narginchk(4, 4);

% ODE_G(___)
% DGDS = ODE_G(___)
nargoutchk(0, 1);



%% Algorithm

% Number of generalized coordinates to extract Q, QDOT, QDDOT from X
nq = rod.NQ;

% Unpack state vector into separate variables
Qs = unbundle(x, 4);
Rs = quat2rotm(Qs);

% Split ODE parameters into separate variables
[~, q] = unbundle(p, [6, 6], nq);

% Calculate strains from generalized coordinates at current path coordinate
xi = boyer2021.kinematics.strains(rod, s, q);

% Split strains into angular and linear strains
[K, G] = unbundle(xi, 3, 3);

% Calculate quaternion multiplication matrix of angular strain
[~, A] = quatmat([0 ; K]);

% Change of state
dgds = rod.L .* [ ...
  ... % d Q / d s
  1.0 / 2.0 * A * Qs ; ...
  ... % d r / d s
  Rs * G ; ...
];



end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.

