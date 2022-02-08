function dxds = backward_sensitivity(rod, s, Q, r, xi, eta, xidot, etadot, xiddot, L, Qa, jQ, jr, jeta, jetadot, jl, jqa)%#codegen
%% BACKWARD_SENSITIVITY Right-hand side of the path-backward ODE
%
% DXDS = BACKWARD_SENSITIVITY(ROD, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, L, QA)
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
%   L                   Description of argument L
%
%   QA                  Description of argument QA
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

% BACKWARD_SENSITIVITY(ROD, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, L, QA)
narginchk(17, 17);

% BACKWARD_SENSITIVITY(___)
% DXDS = BACKWARD_SENSITIVITY(___)
nargoutchk(0, 1);



%% Algorithm

% Change of state
dxds = [ ...
  ... % First, the regular ODE comes in
  cosseroots.ode.backward(rod, s, Q, r, xi, eta, xidot, etadot, xiddot,        jQ, jr, jeta, jetadot) ; ...
  ... % Then the Jacobians come in
        cosseroots.ode.jg(rod, s, Q, r, xi, eta, xidot, etadot, xiddot,        jQ, jr, jeta, jetadot) ; ...
      cosseroots.ode.jeta(rod, s, Q, r, xi, eta, xidot, etadot, xiddot,        jQ, jr, jeta, jetadot) ; ...
   cosseroots.ode.jetadot(rod, s, Q, r, xi, eta, xidot, etadot, xiddot,        jQ, jr, jeta, jetadot) ; ...
   cosseroots.ode.jlambda(rod, s, Q, r, xi, eta, xidot, etadot, xiddot, L,     jQ, jr, jeta, jetadot, jl) ; ...
       cosseroots.ode.jqa(rod, s, Q, r, xi, eta, xidot, etadot, xiddot, L, Qa, jQ, jr, jeta, jetadot, jl, jqa) ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
