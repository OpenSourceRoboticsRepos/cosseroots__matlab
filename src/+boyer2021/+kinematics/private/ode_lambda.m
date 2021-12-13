function dlambdads = ode_lambda(rod, s, x, p)%#codegen
%% ODE_LAMBDA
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

% ODE_LAMBDA(ROD, S, X, P)
narginchk(4, 4);

% ODE_LAMBDA(___)
% DLAMBDADS = ODE_LAMBDA(___)
nargoutchk(0, 1);



%% Algorithm

% Number of generalized coordinates to extract Q, QDOT, QDDOT from X
nq = rod.NQ;

% Unpack state vector into separate variables
[Qs, rs, etas, etasdot, Ls] = unbundle(x, 4, 3, 6, 6, 6);
Rs = quat2rotm(Qs);

% Split ODE parameters into separate variables
[M, q] = unbundle(p, [6, 6], nq);

% Calculate strains from generalized coordinates at current path coordinate
xi = boyer2021.kinematics.strains(rod, s, q);

% Pre-calculate adjoint matrices
adxi    = boyer2021.ady(xi);
adeta   = boyer2021.ady(etas);

% Change of state
dlambdads = transpose(adxi) * Ls + ...
    + M * etasdot + ...
    - transpose(adeta) * M * etas + ...
    + rod.FBar(s, Rs, rs, etas, etasdot);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.

