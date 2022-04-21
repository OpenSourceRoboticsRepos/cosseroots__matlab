function dxds = forward(rod, t, s, Q, r, xi, eta, xidot, etadot, xiddot, jQ, jr, jqe, jeta, jqedot, jetadot, jqeddot)%#codegen
%% FORWARD Right-hand side of the path-forward ODE
%
% DXDS = FORWARD(ROD, T, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, L,
% QA, JQ, JR, JETA, JETADOT)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate forward
%                           sensitivities ODE.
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
%   DXDS                    19x(1+19+3*E)xN array of changes of state and their
%                           sensitivities of forward ODE.
%
% See also:
%   COSSEROOTS.ODE.FORWARD



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-04-21
% Changelog:
%   2022-04-21
%       * Update ODE callbacks to new location in subpackages
%       `cosseroots.ode.kinematics` and `cosseroots.ode.sensitivity`
%   2022-03-15
%       * Add 'See also' section in H1
%       * Move into `SENSITIVITY` subpackage and rename to `FORWARDss`
%   2022-03-14
%       * Add argument `T`
%   2022-03-01
%       * Update H1 documentation
%   2022-02-10
%       * Move reshaping into column vector into this function
%   2022-02-09
%       * Add support for Jacobian with respect to elastic coordinates
%   2022-02-07
%       * Initial release



%% Parse arguments

% FORWARD(ROD, T, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, JQ, JR, JETA, JETADOT)
narginchk(17, 17);

% FORWARD(___)
% DXDS = FORWARD(___)
nargoutchk(0, 1);



%% Algorithm


% Change of state in column-vector form
dxds = reshape( ...
    ... % Matrix form [ DXDS(___) , D DXDS / D ( Y , P) ]
    [ ...
      ... % Regular ODE
      cosseroots.ode.kinematics.forward(rod, t, s, Q, r, xi, eta, xidot, etadot, xiddot) ...
      ... % Sensitivity ODEs
      , [ ...
             cosseroots.ode.sensitivity.g(rod, t, s, Q, r, xi, eta, xidot, etadot, xiddot, jQ, jr, jqe, jeta, jqedot, jetadot, jqeddot) ; ...
           cosseroots.ode.sensitivity.eta(rod, t, s, Q, r, xi, eta, xidot, etadot, xiddot, jQ, jr, jqe, jeta, jqedot, jetadot, jqeddot) ; ...
        cosseroots.ode.sensitivity.etadot(rod, t, s, Q, r, xi, eta, xidot, etadot, xiddot, jQ, jr, jqe, jeta, jqedot, jetadot, jqeddot) ; ...
      ] ...
    ] ...
  , [] ...
  , 1 ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
