function [A, b] = qa(rod, t, s, Q, r, xi, eta, xidot, etadot, xiddot, l, qa, jQ, jr, jqe, jeta, jqedot, jetadot, jqeddot, jl, jqa)%#codegen
%% QA Differential equation of generalized strains with respect to path coordinate
%
% DJQADS = QA(ROD, T, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, L, QA, JQ, JR, JQE,
% JETA, JQEDOT, JETADOT, JQEDDOT, JL, JQA)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate JQA ODE.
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
%   LAMBDA                  6xN vector of cross-section internal stresses.
%
%   QA                      ExN vector of generalized internal stresses.
%
% Outputs:
%
%   JDQADS                  Description of argument DJQADS
%
%   A                       Ex(25+E)xN array of linear form of the ODE.
%
%   B                       Ex(25+4*E)xN vector of linear form of the ODE.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-04-21
% Changelog:
%   2022-04-21
%       * Move function into subpackage `cosseroots.ode.sensitivity`
%       * Rename function to `QA`
%   2022-03-14
%       * Add argument `T`
%   2022-03-11
%       * Update H1 documentation: fix help for dimensions of inputs/outputs
%   2022-03-01
%       * Update H1 documentation
%   2022-02-14
%       * Fix incorrect stripping of dimensions in full system state Jacobian
%   2022-02-09
%       * Add support to return linear ODE matrices A and B
%       * Add support for Jacobian with respect to elastic coordinates
%   2022-02-07
%       * Initial release



%% Parse arguments

% QA(ROD, T, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, L, QA, JQ, JR, JQE, JETA, JQEDOT, JETADOT, JQEDDOT, JL, JQA)
narginchk(21, 21);

% QA(___)
% DJQADS = QA(___)
% [A, B] = QA(___)
nargoutchk(0, 2);



%% Algorithm

% Quick variables
L = rod.Length;
nqe = rod.NQe;
z_nqe_3   = zeros(nqe, 3);
z_nqe_4   = zeros(nqe, 4);
z_nqe_6   = zeros(nqe, 6);
z_nqe_26  = zeros(nqe, 26);
z_nqe_ny  = zeros(nqe, 25 + nqe);
z_nqe_nqe = zeros(nqe, nqe);

phi = cosseroots.basis(rod, s);
B = rod.B;

% Matrix of Jacobians of solution with respect to initial values
jy0 = [ jQ , jr , jeta , jetadot , jl , jqa ];
% Matrix of Jacobians of solution with respect to parameters (elastic
% coordinates)
jp  = [ jqe , jqedot, jqeddot ];
% Total Jacobian of system
jy = [ jy0 , jp ];

% Derivative of function with respect to state vector
%   Y = [ Q , R , ETA , ETADOT , LAMBDA , QA ]
A = [ ...
  ... % d / d Q       % 6 x 4
    z_nqe_4 ...
  ... % d / d r       % 6 x 3
  , z_nqe_3 ...
  ... % d / d eta     % 6 x 6
  , z_nqe_6 ...
  ... % d / d etadot  % 6 x 6
  , z_nqe_6 ...
  ... % d / d lambda  % 6 x 6
  , permute(pagemult(-B, phi), [2, 1, 3]) ...
  ... % d / d qa      % nqe x nqe
  , z_nqe_nqe ...
];

% Derivative of function with respect initial values vector Y0
dfq_dy0 = z_nqe_ny;
% Derivaitve of function with respect to parameters (elastic coordinates)
dfq_dp = [ ...
  ... % d / d qe      % nqe x nqe
    z_nqe_nqe ...
  ... % d / d qedot   % nqe x nqe
  , z_nqe_nqe ...
  ... % d / d qeddot  % nqe x nqe
  , z_nqe_nqe ...
];
b = [ dfq_dy0 , dfq_dp ];

% Scaling to take ODE boundary and rod length into account
A = L * A;
b = L * b;

% DJQADS = QA(___)
if nargout < 2
  % Compose right hand side of ODE
  A = A * jy(1:size(A,2),:) + b;

end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
