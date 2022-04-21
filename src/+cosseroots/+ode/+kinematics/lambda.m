function [A, b] = lambda(rod, t, s, Q, r, xi, eta, xidot, etadot, xiddot, l)%#codegen
%% LAMBDA Differential equation of internal stresses with respect to path coordinate
%
% [A, B] = LAMBDA(ROD, T, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, LAMBDA)
%
% DLAMBDADS = LAMBDA(___)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate LAMBDA ODE.
% 
%   S                       Nx1 array of path coordinates.
%
%   Q                       4xN array of quaternions.
%
%   R                       3xN array of positions.
%
%   XI                      6xN array of strain positions.
%
%   ETA                     6xN array of cross-section twist.
%
%   XIDOT                   6xN array of strain velocities.
%
%   ETADOT                  6xN array of cross-section twist velocities.
%
%   XIDDOT                  6xN array of strain accelerations.
%
%   LAMBDA                  6xN vector of cross-section internal stresses.
%
% Outputs:
%
%   DLAMBDADS               6xN array of changes of cross section forces over
%                           path coordinate.
%
%   A                       6x6xN array of linear form of the ODE.
%
%   B                       6xN vector of linear form of the ODE.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-14
% Changelog:
%   2022-03-14
%       * Add argument `T`
%   2022-03-11
%       * Replace all occurences of `HTP*` with `TFORM*` to stay consistent with
%       MATLAB's robotics toolbox
%   2022-03-01
%       * Update H1 documentation
%   2022-02-22
%       * Take into account that distributed forces are now given in world frame
%       coordinates and must be transformed into body frame coordinates before
%       using
%   2022-02-14
%       * Replace homogeneous transformation matrices by their parameter vector.
%       This now makes use of `htp*` instead of `tform*` functions
%   2022-02-11
%       * Except quaternion Q to be normalized when calling this function
%       * Ensure quaternions are normalized before using them
%   2022-02-04
%       * Move scaling of ODE's into separate lines to that ODE lines are easier
%       to read and look more like the paper version
%   2022-02-03
%       * Update H1 documentation
%       * Vectorize function
%       * Add syntax `[A, B] = LAMBDA(___)`
%       * Introduce ODE scaling factor `ROD.LENGTH` here instead of wrapping ODE
%       * Rename argument `LS` to `LAMBDAS`
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%       * Replace `BOYER2021.ADY` by `ADY`
%       * Replace `BOYER2021.CART2TFORM` by `CART2TFORM`
%   2022-01-24
%       * Update syntax to match object's of class `BOYER2021.BODY.ROD`
%   2022-01-21
%       * Code cleanup
%       * Replace `BOYER2021.FORCES.EXTERNAL` by `BOYER2021.FORCES.DISTRIBUTED`
%   2022-01-20
%       * Move from `private` directory into its own packgae at `boyer2021.ode`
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

% LAMBDA(ROD, T, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, LAMBDA)
narginchk(11, 11);

% LAMBDA(___)
% DLAMBDADS = LAMBDA(___)
% [A, B] = LAMBDA(___)
nargoutchk(0, 2);



%% Algorithm

% Quick variables
L = rod.Length;
M = rod.MassMatrix;
g = tform(Q, r);

% Transformation for external forces
gd = quat2tform(Q);

% Distributed forces along rod in world frame (they are later transformed into
% body frame)
fd = cosseroots.forces.distributed(rod, t, s, g, eta);

% Build matrices for linear ODE
A = permute(ady(xi), [2, 1, 3]);
b = M * etadot + ...
  - permute( ...
      pagemult( ...
          permute( ...
              ady(eta) ...
            , [2, 1, 3] ...
          ) ...
        , permute( ...
            M * eta ...
          , [1, 3, 2] ...
        ) ...
      ) ...
    , [1, 3, 2] ...
  ) + ...
  - permute(pagemult(permute(adg(gd), [2, 1, 3]), permute(fd, [1, 3, 2])), [1, 3, 2]);

% Scaling to take ODE boundary and rod length into account
A = L * A;
b = L * b;

% DLAMBDADS = LAMBDA(___)
if nargout < 2
  % Compose right hand side of ODE
  A = permute(pagemult(A, permute(l, [1, 3, 2])), [1, 3, 2]) + b;

end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
