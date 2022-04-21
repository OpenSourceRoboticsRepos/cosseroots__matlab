function dxds = backward(rod, t, s, Q, r, xi, eta, xidot, etadot, xiddot, l, qa)%#codegen
%% BACKWARD Right-hand side of the path-backward ODE
%
% DXDS = BACKWARD(ROD, T, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, L, QA)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate backward ODE.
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
%   L                       6xN array of cross-section internal stresses.
%
%   QA                      ExN vector of generalized internal stresses.
%
% Outputs:
%
%   DXDS                    (25+E)xN array of changes of state of backward ODE.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-04-21
% Changelog:
%   2022-04-21
%       * Update ODE callbacks to new location in `cosseroots.ode.kinematics`
%       subpackage
%   2022-03-14
%       * Add argument `T`
%   2022-03-01
%       * Update H1 documentation
%   2022-02-07
%       * Fix H1 documentation
%       * Remove suffix `s` in all arguments
%   2022-02-03
%       * Move ODE scaling factor `ROD.LENGTH` into each sub-ODE function
%   2022-02-02
%       * Change interface of function to match other ODE functions taking all
%       evaluated entries of the rod kinematics at path S.
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%   2022-01-24
%       * Update syntax to match object's of class `BOYER2021.BODY.ROD`
%   2021-12-13
%       * Out-source components of ODE into separate functions in package's
%       private functions for easier re-use and code de-duplication
%       * Fix `NARGOUTCHK`
%   2021-11-30
%       * Update to new order of arguments
%       * Update to common syntax and replace tuple `(Q0, R0)` with `G0`
%   2021-11-12
%       * Use `QUATMAT` instead of `QUATMUL` to calculate change of rate of
%       quaternion
%   2021-11-05
%       * Move into package `boyer2021.kinematics`
%   2021-10-07
%       * Initial release



%% Parse arguments

% BACKWARD(ROD, T, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, L, QA)
narginchk(12, 12);

% BACKWARD(___)
% DXDS = BACKWARD(___)
nargoutchk(0, 1);



%% Algorithm

% Change of state
dxds = [ ...
       cosseroots.ode.kinematics.g(rod, t, s, Q, r, xi, eta, xidot, etadot, xiddot) ; ...         % 7   x 1
     cosseroots.ode.kinematics.eta(rod, t, s, Q, r, xi, eta, xidot, etadot, xiddot) ; ...         % 6   x 1
  cosseroots.ode.kinematics.etadot(rod, t, s, Q, r, xi, eta, xidot, etadot, xiddot) ; ...         % 6   x 1
  cosseroots.ode.kinematics.lambda(rod, t, s, Q, r, xi, eta, xidot, etadot, xiddot, l) ; ...      % 6   x 1
      cosseroots.ode.kinematics.qa(rod, t, s, Q, r, xi, eta, xidot, etadot, xiddot, l, qa) ; ...  % nqe x 1
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
