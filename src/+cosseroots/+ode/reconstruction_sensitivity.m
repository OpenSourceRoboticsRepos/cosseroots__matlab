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
% Date: 2022-02-10
% Changelog:
%   2022-02-10
%       * Move reshaping into column vector into this function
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

% Quick variables
nqe = rod.NQe;
sz_eye = 19 + 3 * nqe;

% Selector matrix
sel = eye(sz_eye, sz_eye);
% Remove columns that represent QEDDOT
sel(:,end-nqe+1:end) = [];
% Remove columns that represent ETADOT
sel(:,13 + [1,2,3,4,5,6]) = [];

% Change of state in column-vector form
dxds = reshape( ...
    ... % Matrix form [ DXDS(___) , D DXDS / D ( Y , P) ]
    [ ...
      ... % Regular ODE
      cosseroots.ode.reconstruction(rod, s, Q, r, xi, eta, xidot, etadot, xiddot) ...
      ... % Sensitivity ODEs
      , [ ...
             cosseroots.ode.jg(rod, s, Q, r, xi, eta, xidot, etadot, xiddot, jQ, jr, jqe, jeta, jqedot, jetadot, jqeddot) ; ...
           cosseroots.ode.jeta(rod, s, Q, r, xi, eta, xidot, etadot, xiddot, jQ, jr, jqe, jeta, jqedot, jetadot, jqeddot) ; ...
      ] * sel ...
    ] ...
  , [] ...
  , 1 ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
