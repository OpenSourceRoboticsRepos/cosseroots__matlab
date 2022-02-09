function dxds = reconstruction_sensitivity(rod, s, Q, r, xi, eta, xidot, etadot, xiddot, jQ, jr, jqe, jeta, jqedot, jetadot, jqeddot)%#codegen
%% RECONSTRUCTION_SENSITIVITY Right-hand side of the path-forward ODE
%
% DXDS = RECONSTRUCTION_SENSITIVITY(ROD, S, Q, R, XI, ETA, XIDOT, ETADOT,
% XIDDOT, JQ, JR, JETA, JETADOT)
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   S                   Description of argument S
%
%   Q                   Description of argument Q
%
%   R                   Description of argument R
%
%   XI                  Description of argument XI
%
%   ETA                 Description of argument ETA
%
%   XIDOT               Description of argument XIDOT
%
%   ETADOT              Description of argument ETADOT
%
%   XIDDOT              Description of argument XIDDOT
%
% Outputs:
%
%   DXDS               Description of argument DXDS



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-09
% Changelog:
%   2022-02-09
%       * Add support for Jacobian with respect to elastic coordinates
%   2022-02-07
%       * Initial release



%% Parse arguments

% RECONSTRUCTION_SENSITIVITY(ROD, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, JQ, JR, JETA, JETADOT)
narginchk(16, 16);

% RECONSTRUCTION_SENSITIVITY(___)
% DXDS = RECONSTRUCTION_SENSITIVITY(___)
nargoutchk(0, 1);



%% Algorithm

% Selector matrix
sel = eye(55, 55);
% Remove columns that represent ETADOT
sel(:,13 + [1,2,3,4,5,6]) = [];

% Change of state as matrix (will be turned into a vector in the outer call)
dxds = [ ...
  ... % Regular ODE
  cosseroots.ode.reconstruction(rod, s, Q, r, xi, eta, xidot, etadot, xiddot) ...
  ... % Sensitivity ODEs
  , [ ...
         cosseroots.ode.jg(rod, s, Q, r, xi, eta, xidot, etadot, xiddot, jQ, jr, jqe, jeta, jqedot, jetadot, jqeddot) ; ...
       cosseroots.ode.jeta(rod, s, Q, r, xi, eta, xidot, etadot, xiddot, jQ, jr, jqe, jeta, jqedot, jetadot, jqeddot) ; ...
  ] * sel ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
