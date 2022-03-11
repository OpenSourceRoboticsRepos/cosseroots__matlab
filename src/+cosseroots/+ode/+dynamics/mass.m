function M = mass(rod, ~, y, p)
%% MASS 
%
% M = MASS(ROD, T, Y, P)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time for which to calculate mass matrix.
%
%   Y                       State vector defined as
%                           Y = [ G0 , QE , ETA0 , QEDOT ].
%
%   P                       Additional parameter vector defined as
%                           P = [ F1(:) ; QAD(:) ].
%
% Outputs:
%
%   M                       (6+Q)x(6+Q) mass matrix of system.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-11
% Changelog:
%   2022-03-11
%       * Replace all occurences of `HTP*` with `TFORM*` to stay consistent with
%       MATLAB's robotics toolbox
%   2022-03-01
%       * Update H1 documentation
%   2022-02-14
%       * Replace homogeneous transformation matrices by their parameter vector.
%       This now makes use of `htp*` instead of `tform*` functions
%   2022-02-11
%       * Add Todo section
%       * Ensure quaternions are normalized before using them
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%       * Replace `BOYER2021.CART2TFORM` by `CART2TFORM`
%   2022-01-21
%       * Move into package `BOYER2021.ODE.DYNAMICS`
%       * Rename to `MASS`
%       * Change function signature and replace single argument `QAD` with
%       parameter vector `P`
%   2021-12-14
%       * Rename variables of generalized strains to `QE`, `QEDOT`, `QEDDOT`
%       respectively to reduce ambiguity of variable with conventional
%       generalized coordinates Q or with a quaternion Q
%   2021-11-30
%       * Update to new order of arguments
%       * Update to common syntax and replace tuple `(Q0, R0)` with `G0`
%   2021-11-15
%       * Better structuring and sectioning of code
%   2021-11-12
%       * Initial release
% Todo:
%   * Update argument syntax to match other ODE functions i.e., replace X and P
%   by [Q, R, ETA, ETADOT] and [QE, QEDOT, QEDDOT, F1], respectively.



%% Parse arguments

% MASS(ROD, T, Y, P)
narginchk(4, 4);

% MASS(___)
% M = MASS(___)
nargoutchk(0, 1);



%% Calculate mass matrix

% Number of states of positions
nqe = rod.NQe;
% Number of position states
nx    = 4 + 3 + nqe;
% Number of velocity states
nxdot = 3 + 3 + nqe;

% Split state into position and velocity components
[x, xdot] = unbundle(y, nx, nxdot);

% Position of reference frame and generalized strain parameters
[Q0, r0, qe]  = unbundle(x, 4, 3, nqe);
g0 = tform(Q0, r0);

% Split parameter vector into external forces and generalized accutation forces
[F1, Qad] = unbundle(p, 6, -1);

% Twist of reference frame and generalized strain rates
[eta0, qedot] = unbundle(xdot, 6, nqe);

% Call the inverse NE algorithm to calculate the system's mass matrix
[~, ~, Mxdot] = cosseroots.dynamics.lagrangian(rod, g0, qe, eta0, qedot, F1);

% Mass matrix padded with integrator chain
M = blkdiag(eye(nx, nx), Mxdot);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
