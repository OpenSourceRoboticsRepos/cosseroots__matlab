function djgds = g(rod, t, s, Q, r, xi, eta, xidot, etadot, xiddot, jQ, jr, jqe, jeta, jqedot, jetadot, jqeddot)%#codegen
%% G Differential equation of coordinate transformation with respect to path coordinate
%
% DJGDS = G(ROD, T, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, JQ, JR, JETA,
% JETADOT)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate JG ODE.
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
%   DGDS                    Description of argument DGDS



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-04-21
% Changelog:
%   2022-04-21
%       * Move function into subpackage `cosseroots.ode.sensitivity`
%       * Rename function to `G`
%   2022-03-14
%       * Add argument `T`
%   2022-03-01
%       * Update H1 documentation
%   2022-02-14
%       * Fix incorrect stripping of dimensions in full system state Jacobian
%   2022-02-09
%       * Add support for Jacobian with respect to elastic coordinates
%   2022-02-07
%       * Initial release



%% Parse arguments

% G(ROD, T, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, JQ, JR, JETA, JETADOT)
narginchk(17, 17);

% G(___)
% DGDS = G(___)
nargoutchk(0, 1);



%% Algorithm

djgds = [ ...
  ... % d / ds ( d Q / d y )
  cosseroots.ode.sensitivity.q(rod, t, s, Q, r, xi, eta, xidot, etadot, xiddot, jQ, jr, jqe, jeta, jqedot, jetadot, jqeddot) ; ...
  ... % d / ds ( d r / d y )
  cosseroots.ode.sensitivity.r(rod, t, s, Q, r, xi, eta, xidot, etadot, xiddot, jQ, jr, jqe, jeta, jqedot, jetadot, jqeddot) ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
