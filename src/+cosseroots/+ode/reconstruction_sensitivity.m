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

dxfds = cosseroots.ode.reconstruction(rod, s, Q, r, xi, eta, xidot, etadot, xiddot);
djgds = cosseroots.ode.jg(rod, s, Q, r, xi, eta, xidot, etadot, xiddot, jQ, jr, jeta, jetadot);
djetads = cosseroots.ode.jeta(rod, s, Q, r, xi, eta, xidot, etadot, xiddot, jQ, jr, jeta, jetadot);

% And build total state vector change
dxds = [ ...
  dxfds ...
  , [ ...
      djgds(:,[1,2,3,4,5,6,7,8,9,10,11,12,13]) ; ...
    djetads(:,[1,2,3,4,5,6,7,8,9,10,11,12,13]) ; ...
  ] ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
