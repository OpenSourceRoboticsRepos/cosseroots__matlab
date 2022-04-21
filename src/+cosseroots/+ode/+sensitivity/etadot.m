function [A, b] = etadot(rod, t, s, Q, r, xi, eta, xidot, etadot, xiddot, jQ, jr, jqe, jeta, jqedot, jetadot, jqeddot)%#codegen
%% ETADOT Differential equation of accelerations with respect to twists
%
% DJETADS = ETADOT(ROD, T, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, JQ, JR, JQE, JETA, JQEDOT, JETADOT, JQEDDOT)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate JETADOT ODE.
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
%   DJETADOTDS              Description of argument DJETADOTDS
%
%   A                       6x19xN array of linear form of the ODE.
%
%   B                       6xN vector of linear form of the ODE.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-04-21
% Changelog:
%   2022-04-21
%       * Move function into subpackage `cosseroots.ode.sensitivity`
%       * Rename function to `ETADOT`
%   2022-03-14
%       * Add argument `T`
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

% ETADOT(ROD, T, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, JQ, JR, JQE, JETA, JQEDOT, JETADOT, JQEDDOT)
narginchk(17, 17);

% ETADOT(___)
% DJETDOTAS = ETADOT(___)
% [A, B] = ETADOT(___)
nargoutchk(0, 2);



%% Algorithm

% Quick variables
L = rod.Length;
nqe = rod.NQe;
z_6_3   = zeros(6, 3);
z_6_4   = zeros(6, 4);
z_6_19  = zeros(6, 19);

phi = cosseroots.basis(rod, s);
B = rod.B;

% Jacobian of strains wrt elastic coordinates
jxi     = pagemult(B, phi);
jxidot  = pagemult(B, phi);
jxiddot = pagemult(B, phi);

% Matrix of Jacobians of solution with respect to initial values
jy0 = [ jQ , jr , jeta , jetadot ];
% Matrix of Jacobians of solution with respect to parameters (elastic
% coordinates)
jp  = [ jqe , jqedot, jqeddot ];
% Total Jacobian of system
jy = [ jy0 , jp ];

% Derivative of function with respect to state vector
%   Y = [ Q , R , ETA , ETADOT ]
A = [ ...
  ... % d / d Q       % 6 x 4
    z_6_4 ...
  ... % d / d r       % 6 x 3
  , z_6_3 ...
  ... % d / d eta     % 6 x 6
  , -ady(xidot) ...
  ... % d / d etadot  % 6 x 6
  , -ady(xi) ...
];

% Derivative of function with respect initial values vector Y0
dfq_dy0 = z_6_19;
% Derivaitve of function with respect to parameters (elastic coordinates)
dfq_dp = [ ...
  ... % d / d qe      % 6 x nqe
    permute(pagemult(-ady(jxi), permute(etadot, [1, 3, 2])), [1, 3, 2]) ...
  ... % d / d qedot   % 6 x nqe
  , permute(pagemult(-ady(jxidot), permute(eta, [1, 3, 2])), [1, 3, 2]) ...
  ... % d / d qeddot  % 6 x nqe
  , jxiddot ...
];
b = [ dfq_dy0 , dfq_dp ];

% Scaling to take ODE boundary and rod length into account
A = L * A;
b = L * b;

% DJETADOTDS = ETADOT(___)
if nargout < 2
  % Compose right hand side of ODE
  A = A * jy(1:size(A,2),:) + b;

end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
