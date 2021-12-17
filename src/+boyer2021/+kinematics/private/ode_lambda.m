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
% Date: 2021-12-17
% Changelog:
%   2021-12-17
%       * Revert positive sign of $\bar{F}$ to negative sign to match paper and
%       to match consideration of the rod
%   2021-12-15
%       * Introduce `BOYER2021.FORCES.EXTERNAL` into ODE to better handle
%       external forces on the rod at all points of S
%   2021-12-14
%       * Rename variables of generalized strains to `QE`, `QEDOT`, `QEDDOT`
%       respectively to reduce ambiguity of variable with conventional
%       generalized coordinates Q or with a quaternion Q
%   2021-12-13
%       * Initial release



%% Parse arguments

% ODE_LAMBDA(ROD, S, X, P)
narginchk(4, 4);

% ODE_LAMBDA(___)
% DLAMBDADS = ODE_LAMBDA(___)
nargoutchk(0, 1);



%% Algorithm

% Number of generalized coordinates to extract QE, QEDOT, QEDDOT from X
nqe = rod.NQe;

% Unpack state vector into separate variables
[Qs, rs, etas, etasdot, Ls] = unbundle(x, 4, 3, 6, 6, 6);
gs = boyer2021.cart2tform(quat2rotm(Qs), rs);

% Split ODE parameters into separate variables
[M, qe] = unbundle(p, [6, 6], nqe);

% Calculate strains from generalized coordinates at current path coordinate
xi = boyer2021.kinematics.strains(rod, s, qe);

% Pre-calculate adjoint matrices
adxi  = boyer2021.ady(xi);
adeta = boyer2021.ady(etas);

% Change of state
dlambdads = transpose(adxi) * Ls + ...
    + M * etasdot + ...
    - transpose(adeta) * M * etas + ...
    - boyer2021.forces.external(rod, s, gs, etas);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.

