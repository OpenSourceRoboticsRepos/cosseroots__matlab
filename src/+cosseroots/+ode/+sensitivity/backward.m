function dxds = backward(rod, t, s, Q, r, xi, eta, xidot, etadot, xiddot, l, qa, jQ, jr, jqe, jeta, jqedot, jetadot, jqeddot, jl, jqa)%#codegen
%% BACKWARD Right-hand side of the path-backward ODE
%
% DXDS = BACKWARD(ROD, T, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT,
% L, QA, JQ, JR, JQE, JETA, JQEDOT, JETADOT, JQEDDOT, JL, JQA)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate backward
%                           sensitivites ODE.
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
%   DXDS                    (25+E)x(1+25+E+3*E)xN array of changes of state
%                           and their sensitivities of backward ODE.
%
% See also:
%   COSSEROOTS.ODE.BACKWARD



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-04-21
% Changelog:
%   2022-04-21
%       * Update ODE callbacks to new location in subpackages
%       `cosseroots.ode.kinematics` and `cosseroots.ode.sensitivity`
%   2022-03-15
%       * Add 'See also' section in H1
%       * Move into `SENSITIVITY` subpackage and rename to `BACKWARD`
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

% BACKWARD(ROD, T, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, L, QA, JQ, JR, JQE, JETA, JQEDOT, JETADOT, JQEDDOT, JL, JQA)
narginchk(21, 21);

% BACKWARD(___)
% DXDS = BACKWARD(___)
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
      cosseroots.ode.kinematics.backward(rod, t, s, Q, r, xi, eta, xidot, etadot, xiddot, l, qa) ...
      ... % Sensitivity ODEs
      , [ % [ d / d Q , d / d r , d / d eta , d / d etadot , d / d qe , d / d qedot , d / dqeddot , d / d l , d / d qa ]
          cosseroots.ode.sensitivity.g(rod, t, s, Q, r, xi, eta, xidot, etadot, xiddot,        jQ, jr, jqe, jeta, jqedot, jetadot, jqeddot) * sel_46 ; ...
        cosseroots.ode.sensitivity.eta(rod, t, s, Q, r, xi, eta, xidot, etadot, xiddot,        jQ, jr, jqe, jeta, jqedot, jetadot, jqeddot) * sel_46 ; 
     cosseroots.ode.sensitivity.etadot(rod, t, s, Q, r, xi, eta, xidot, etadot, xiddot,        jQ, jr, jqe, jeta, jqedot, jetadot, jqeddot) * sel_46 ; ...
     cosseroots.ode.sensitivity.lambda(rod, t, s, Q, r, xi, eta, xidot, etadot, xiddot, l,     jQ, jr, jqe, jeta, jqedot, jetadot, jqeddot, jl) * sel_52 ;
         cosseroots.ode.sensitivity.qa(rod, t, s, Q, r, xi, eta, xidot, etadot, xiddot, l, qa, jQ, jr, jqe, jeta, jqedot, jetadot, jqeddot, jl, jqa) ; ...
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
