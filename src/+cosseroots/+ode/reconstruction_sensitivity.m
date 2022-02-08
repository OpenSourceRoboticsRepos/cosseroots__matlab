function dxds = reconstruction_sensitivity(rod, s, Q, r, xi, eta, xidot, etadot, xiddot, jQ, jr, jeta, jetadot)%#codegen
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
% Date: 2022-02-07
% Changelog:
%   2022-02-07
%       * Initial release



%% Parse arguments

% RECONSTRUCTION_SENSITIVITY(ROD, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, JQ, JR, JETA, JETADOT)
narginchk(13, 13);

% RECONSTRUCTION_SENSITIVITY(___)
% DXDS = RECONSTRUCTION_SENSITIVITY(___)
nargoutchk(0, 1);



%% Algorithm

% Persisten index of subscript selector of Jacobian ODE's
persistent mSub

if isempty(mSub)
  mSub = [ ...
    eye(13, 13) ; ...
    zeros(6, 13) ; ...
  ];
end

% Change of state as matrix (will be turned into a vector in the outer call
dxds = [ ...
  ... % Regular ODE
  cosseroots.ode.reconstruction(rod, s, Q, r, xi, eta, xidot, etadot, xiddot) ...
  ... % Sensitivity ODEs
  , [ ...
         cosseroots.ode.jg(rod, s, Q, r, xi, eta, xidot, etadot, xiddot, jQ, jr, jeta, jetadot) ; ...
       cosseroots.ode.jeta(rod, s, Q, r, xi, eta, xidot, etadot, xiddot, jQ, jr, jeta, jetadot) ; ...
  ] * mSub ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
