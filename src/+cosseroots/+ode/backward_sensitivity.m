function dxds = backward_sensitivity(rod, s, Q, r, xi, eta, xidot, etadot, xiddot, l, qa, jQ, jr, jqe, jeta, jqedot, jetadot, jqeddot, jl, jqa)%#codegen
%% BACKWARD_SENSITIVITY Right-hand side of the path-backward ODE
%
% DXDS = BACKWARD_SENSITIVITY(ROD, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, L,
% QA)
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
% Date: 2022-02-10
% Changelog:
%   2022-02-10
%       * Move reshaping into column vector into this function
%   2022-02-09
%       * Add support for Jacobian with respect to elastic coordinates
%   2022-02-07
%       * Initial release



%% Parse arguments

% BACKWARD_SENSITIVITY(ROD, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, L, QA)
narginchk(20, 20);

% BACKWARD_SENSITIVITY(___)
% DXDS = BACKWARD_SENSITIVITY(___)
nargoutchk(0, 1);



%% Algorithm

nqe = rod.NQe;
nqe3 = 3 * nqe;
sel_46 = [ [ eye(19, 19) ; zeros(nqe3, 19) ] , zeros(19 + nqe3, 6) , zeros(19 + nqe3, nqe) , [ zeros(19, nqe3) ; eye(nqe3, nqe3) ] ];
sel_52 = [ [ eye(25, 25) ; zeros(nqe3, 25) ] , zeros(25 + nqe3, nqe) , [ zeros(25, nqe3) ; eye(nqe3, nqe3) ] ];

% Change of state in column-vector form
dxds = reshape( ...
      ... % Matrix form [ DXDS(___) , D DXDS / D ( Y , P) ]
      [ ...
      ... % Regular ODE
      cosseroots.ode.backward(rod, s, Q, r, xi, eta, xidot, etadot, xiddot, l, qa) ...
      ... % Sensitivity ODEs
      , [ % [ d / d Q , d / d r , d / d eta , d / d etadot , d / d qe , d / d qedot , d / dqeddot , d / d l , d / d qa ]
          cosseroots.ode.jg(rod, s, Q, r, xi, eta, xidot, etadot, xiddot,        jQ, jr, jqe, jeta, jqedot, jetadot, jqeddot) * sel_46 ; ...
        cosseroots.ode.jeta(rod, s, Q, r, xi, eta, xidot, etadot, xiddot,        jQ, jr, jqe, jeta, jqedot, jetadot, jqeddot) * sel_46 ; 
     cosseroots.ode.jetadot(rod, s, Q, r, xi, eta, xidot, etadot, xiddot,        jQ, jr, jqe, jeta, jqedot, jetadot, jqeddot) * sel_46 ; ...
     cosseroots.ode.jlambda(rod, s, Q, r, xi, eta, xidot, etadot, xiddot, l,     jQ, jr, jqe, jeta, jqedot, jetadot, jqeddot, jl) * sel_52 ;
         cosseroots.ode.jqa(rod, s, Q, r, xi, eta, xidot, etadot, xiddot, l, qa, jQ, jr, jqe, jeta, jqedot, jetadot, jqeddot, jl, jqa) ; ...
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
