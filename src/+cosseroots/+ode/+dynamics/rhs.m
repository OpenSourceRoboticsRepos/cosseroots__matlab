function ddxdt = rhs(rod, t, xk, xe, p)%#codegen
%% RHS Right-hand side of first-order ODE of rod forward dynamics
%
% DDXDT = RHS(ROD, T, XK, XE, P) calculates the right-hand side of the
% second-order ODE of forward dynamics.
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time for which to calculate right hand side.
%
%   XK                      Kinematic state structure with fields
%                             g       7x1
%                             eta     6x1
%                             etadot  6x1
%
%   XE                      Joint state structure with fields
%                             q       Ex1
%                             qd      Ex1
%                             qddot   Ex1
%
%   P                       Parameter structure with fields
%                             rod     Rod object
%                             F0      6x1 distal force in world frame
%                             F1      6x1 distal force in world frame
%
% Outputs:
%
%   DDXDT                   (6+E)x1 array of accelerations.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-07-28
% Changelog:
%   2022-07-28
%       * Add support for F0 on rod's proximal ends
%   2022-05-02
%       * Update function signature to accept new COSSEROOTS.STATE structures
%       make function interface cleaner
%   2022-03-15
%       * Replace placeholder argument `~` with `T`
%   2022-03-11
%       * Change behavior of function to match with other ODE functions in that
%       it now returns the right-hand side of the second-order forward dynamics
%       ODE.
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
%   * Add support for using F0 and Qad in a forward-dynamics simulation



%% Parse arguments

persistent z6
if isempty(z6)
  % 6x1 vector of zeros for faster calculation
  z6 = [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ];
end

% RHS(ROD, T, XK, XE, P)
narginchk(5, 5);

% RHS(___)
% DYDT = RHS(___)
nargoutchk(0, 1);



%% Calculate right-hand side

% Vector of generalized external acceleration forces
F0Qa = [ ...
  transpose(adg(quat2tform(tform2quat(xk.g)))) * p.F0 ; ...
  p.Qad ; ...
];

% Call the inverse NE algorithm to calculate constant and velocity-dependent
% forces
[FcQc, FvQv] = cosseroots.dynamics.lagrangian(rod, t, xk, xe, p.F1);

% Calculate internal dynamics of generalized coordinates
F0Qq = [ ...
  z6 ; ...
  rod.GeneralizedStiffnessMatrix * xe.q + ...
  + rod.GeneralizedDampingMatrix * xe.qdot ; ...
];

% Calculate right-hand side
ddxdt = F0Qa + ...
      - FcQc + ...
      - FvQv + ...
      - F0Qq;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
