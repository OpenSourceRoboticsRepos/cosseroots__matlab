function [A, b] = etadot(rod, t, s, Q, r, xi, eta, xidot, etadot, xiddot)%#codegen
%% ETADOT Differential equation of accelerations with respect to path coordinate
%
% [A, B] = ETADOT(ROD, T, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT)
%
% DETADOTDS = ETADOT(___)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate ETADOT ODE.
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
% Outputs:
%
%   DETADOTDS               6xN array of changes of cross section twist
%                           velocities over path coordinate.
%
%   A                       6x6xN matrix A of linear form of the ODE.
%
%   B                       6xN vector of linear form of the ODE.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-14
% Changelog:
%   2022-03-14
%       * Add argument `T`
%   2022-03-01
%       * Update H1 documentation
%   2022-02-07
%       * Fix H1 documentation
%   2022-02-04
%       * Move scaling of ODE's into separate lines to that ODE lines are easier
%       to read and look more like the paper version
%   2022-02-03
%       * Update H1 documentation
%       * Vectorize function
%       * Add syntax `[A, B] = ETADOT(___)`
%       * Introduce ODE scaling factor `ROD.LENGTH` here instead of wrapping ODE
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%       * Replace `BOYER2021.ADY` by `ADY`
%   2022-01-21
%       * Code cleanup
%   2022-01-20
%       * Move from `private` directory into its own packgae at `boyer2021.ode`
%   2021-12-14
%       * Rename variables of generalized strains to `QE`, `QEDOT`, `QEDDOT`
%       respectively to reduce ambiguity of variable with conventional
%       generalized coordinates Q or with a quaternion Q
%   2021-12-13
%       * Initial release



%% Parse arguments

% ETADOT(ROD, T, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT)
narginchk(10, 10);

% ETADOT(___)
% DETADTDS = ETADOT(___)
% [A, B] = ETADOT(___)
nargoutchk(0, 2);



%% Algorithm

% Quick variables
L = rod.Length;

% Build matrices for linear ODE
A = -ady(xi);
b = permute(pagemult(-ady(xidot), permute(eta, [1, 3, 2])), [1, 3, 2]) + ...
    + xiddot;

% Scaling to take ODE boundary and rod length into account
A = L * A;
b = L * b;

% DETADOTDS = ETADOT(___)
if nargout < 2
  % Compose right hand side of ODE
  A = permute(pagemult(A, permute(etadot, [1, 3, 2])), [1, 3, 2]) + b;

end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
