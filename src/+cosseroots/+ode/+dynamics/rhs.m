function dydt = rhs(rod, ~, y, p)
%% RHS Right-hand side of first-order ODE of rod forward dynamics
%
% DYDT = RHS(ROD, T, Y, P)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time for which to calculate right hand side.
%
%   Y                       State vector defined as
%                           Y = [ G0 , QE , ETA0 , QEDOT ].
%
%   P                       Additional parameter vector defined as
%                           P = [ F1(:) ; QAD(:) ].
%
% Outputs:
%
%   DYDT                    (4+3+Q+6+Q)x1 array of changes of state Y with
%                           respect to time.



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
%       * Remove normalization of quaternions
%   2022-02-11
%       * Add Todo section
%       * Ensure quaternions are normalized before using them
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%       * Replace `BOYER2021.CART2TFORM` by `CART2TFORM`
%   2022-01-24
%       * Update syntax to match object's of class `BOYER2021.BODY.ROD`
%   2022-01-21
%       * Move into package `BOYER2021.ODE.DYNAMICS`
%       * Rename to `RHS`
%       * Change function signature and replace single argument `QAD` with
%       parameter vector `P`
%   2022-01-19
%       * Use `UNBUNDLE` more often
%       * Fix variable names to make them more expressive
%   2021-12-14
%       * Rename variables of generalized strains to `QE`, `QEDOT`, `QEDDOT`
%       respectively to reduce ambiguity of variable with conventional
%       generalized coordinates Q or with a quaternion Q
%   2021-11-30
%       * Update to new order of arguments
%       * Update to common syntax and replace tuple `(Q0, R0)` with `G0`
%   2021-11-15
%     * Replace `QUATMUL` with `QUATMAT` in time-reconstruction equation
%   2021-11-12
%     * Rename to `ODEFUN_RHS` and calculate only right-hand side of ODE i.e.,
%     not including the mass matrix
%   2021-10-21
%     * Initial release
% Todo:
%   * Update argument syntax to match other ODE functions i.e., replace X and P
%   by [Q, R, ETA, ETADOT] and [QE, QEDOT, QEDDOT, F1], respectively.



%% Parse arguments

persistent z6
if isempty(z6)
  % 6x1 vector of zeros for faster calculation
  z6 = [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ];
end

% ODEFUN_RHS(ROD, T, Y, QAD)
narginchk(4, 4);

% ODEFUN_RHS(___)
% DYDT = ODEFUN_RHS(___)
nargoutchk(0, 1);



%% Calculate right-hand side

% Number of states of positions
nqe = rod.NQe;

% Split state into position and velocity components
[x, xdot] = unbundle(y, 4 + 3 + nqe, 3 + 3 + nqe);

% Position of reference frame and generalized strain parameters
[Q0, r0, qe]  = unbundle(x, 4, 3, nqe);
g0 = tform(Q0, r0);
R0 = tform2rotm(Q0);

% Split parameter vector into external forces and generalized accutation forces
[F1, Qad] = unbundle(p, 6, -1);

% Twist of reference frame and generalized strain rates
[eta0, qedot] = unbundle(xdot, 6, nqe);

% Vector of generalized external acceleration forces
F0Qa = [ ...
  z6 ; ...
  Qad ; ...
];

% Call the inverse NE algorithm to calculate constant and velocity-dependent
% forces
[FcQc, FvQv] = cosseroots.dynamics.lagrangian(rod, g0, qe, eta0, qedot, F1);

% Extract angular and linear velocity of the reference cross-section frame
[O0, V0] = unbundle(eta0, 3, 3);

% Calculate quaternion multiplication matrix of angular velocity
[~, A] = quatmat([0; O0]);

% Change of positions including the time-reconstruction equation
dpdt = [ ...
  1.0 / 2.0 * A * Q0 ; ...
  R0 * V0 ; ...
  qedot ; ...
];

% Calculate internal dynamics of generalized coordinates
F0Qq = [ ...
  z6 ; ...
  rod.GeneralizedStiffnessMatrix * qe + ...
    + rod.GeneralizedDampingMatrix * qedot ; ...
];

% Calculate change of velocities
dvdt = F0Qa + ...
      - FcQc + ...
      - FvQv + ...
      - F0Qq;

% Build vector of all changes of state
dydt = [ ...
  dpdt ; ...
  dvdt ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
