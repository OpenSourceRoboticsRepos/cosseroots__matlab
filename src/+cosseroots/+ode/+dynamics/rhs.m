function dydt = rhs(rod, ~, g0, qe, eta0, qedot, F1)%#codegen
%% RHS Right-hand side of first-order ODE of rod forward dynamics
%
% DYDT = RHS(ROD, T, G0, QE, ETA0, QEDOT, F1)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time for which to calculate right hand side.
%
%   G0                      7x1 homogeneous transformation paramter of
%                           configuration of proximal cross section.
%
%   QE                      Ex1 vector of elastic positions.
%
%   ETA0                    6x1 vector of proximal twists.
%
%   QEDOT                   Ex1 vector of elastic velocities.
%
%   F1                      6x1 vector of distal force in world frame.
%
% Outputs:
%
%   DDXDT                   (6+E)x1 array of accelerations 



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-11
% Changelog:
%   2022-03-11
%       * Update H1 documentation: fix help for dimensions of inputs/outputs
%       * Update function syntax to match that of other ODE functions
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

% RHS(ROD, T, G0, QE, ETA0, QEDOT, F1)
narginchk(7, 7);

% RHS(___)
% DYDT = RHS(___)
nargoutchk(0, 1);



%% Calculate right-hand side

% Vector of generalized external acceleration forces
F0Qa = [ ...
  z6 ; ...
  zeros(rod.NQe, 1) ; ...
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
