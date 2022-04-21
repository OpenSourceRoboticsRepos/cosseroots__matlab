function [A, b] = q(rod, t, s, Q, r, xi, eta, xidot, etadot, xiddot)%#codegen
%% Q Differential equation of Quaternions with respect to path coordinate
%
% [A, B] = Q(ROD, T, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT)
%
% DQDS = Q(___)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate Q ODE.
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
%   DQDS                    4xN array of changes of quaternion over path
%                           coordinate.
%
%   A                       4x4xN array of linear form of the ODE.
%
%   B                       4xN vector of linear form of the ODE.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-14
% Changelog:
%   2022-03-14
%       * Add argument `T`
%   2022-03-01
%       * Update H1 documentation
%   2022-02-07
%       * Change internal variables for less confusing names
%   2022-02-04
%       * Move scaling of ODE's into separate lines to that ODE lines are easier
%       to read and look more like the paper version
%   2022-02-03
%       * Update H1 documentation
%       * Vectorize function
%       * Add syntax `[A, B] = Q(___)`
%       * Introduce ODE scaling factor `ROD.LENGTH` here instead of wrapping ODE
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%   2022-01-21
%       * Code cleanup
%   2022-01-20
%       * Move from `private` directory into its own packgae at `boyer2021.ode`
%   2022-01-18
%       * Initial release



%% Parse arguments

% Q(ROD, T, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT)
narginchk(10, 10);

% Q(___)
% DQDS = Q(___)
% [A, B] = Q(___)
nargoutchk(0, 2);



%% Algorithm

% Quick variables
L = rod.Length;

% Split strains into angular and linear strains
[K, ~] = cosseroots.kinematics.splitstrain(xi);

% Build matrices of quaternion ODE
[~, A_k] = quatmat([zeros(1, numel(s)) ; K]);

% Build matrices for linear ODE
A = 1.0 / 2.0 * A_k;
b = zeros(4, numel(s));

% Scaling to take ODE boundary and rod length into account
A = L * A;
b = L * b;

% DQDS = Q(___)
if nargout < 2
  % Compose right hand side of ODE
  A = permute(pagemult(A, permute(Q, [1, 3, 2])), [1, 3, 2]) + b;

end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
