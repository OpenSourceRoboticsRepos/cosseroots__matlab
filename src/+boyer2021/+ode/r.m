function drds = r(rod, s, x, p)%#codegen
%% R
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
%   DRDS                    Description of argument DRDS



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-01-20
% Changelog:
%   2022-01-20
%       * Move from `private` directory into its own packgae at `boyer2021.ode`
%   2022-01-18
%       * Initial release



%% Parse arguments

% R(ROD, S, X, P)
narginchk(4, 4);

% R(___)
% DGDS = R(___)
nargoutchk(0, 1);



%% Algorithm

% Number of generalized coordinates to extract QE, QEDOT, QEDDOT from X
nqe = rod.NQe;

% Unpack state vector into separate variables
Qs = unbundle(x, 4);
Rs = quat2rotm(Qs);

% Split ODE parameters into separate variables
[~, qe] = unbundle(p, [6, 6], nqe);

% Calculate strains from generalized coordinates at current path coordinate
xi = boyer2021.kinematics.strains(rod, s, qe);

% Extract linear strains
[~, G] = unbundle(xi, 3, 3);

% Change of state
drds = Rs * G;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.

