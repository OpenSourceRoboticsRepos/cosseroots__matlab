function [A, b] = q(rod, t, s, Q, r, xi, eta, xidot, etadot, xiddot, jQ, jr, jqe, jeta, jqedot, jetadot, jqeddot)%#codegen
%% Q Differential equation of Quaternions with respect to path coordinate
%
% DJQDS = Q(ROD, T, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, JQ, JR, JQE, JETA,
% JQEDOT, JETADOT, JQEDDOT)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate JQ ODE.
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
%   DQDS                    Description of argument DQDS
%
%   A                       4x19xN array of linear form of the ODE.
%
%   B                       6xN vector of linear form of the ODE.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-04-21
% Changelog:
%   2022-04-21
%       * Move function into subpackage `cosseroots.ode.sensitivity`
%       * Rename function to `Q`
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

% Q(ROD, T, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, JQ, JR, JQE, JETA, JQEDOT, JETADOT, JQEDDOT)
narginchk(17, 17);

% Q(___)
% DJQDS = Q(___)
% [A, B] = Q(___)
nargoutchk(0, 2);



%% Algorithm

% Quick variables
L = rod.Length;
nqe = rod.NQe;
z_4_3   = zeros(4, 3);
z_4_6   = zeros(4, 6);
z_4_19  = zeros(4, 19);
z_4_nqe = zeros(4, nqe);

B = rod.B;
phi = cosseroots.basis(rod, s);

% Split strains into angular and linear strains
[K, ~] = cosseroots.kinematics.splitstrain(xi);

% Jacobian of strains wrt elastic coordinates
jxi = pagemult(B, phi);

% Jacobian of angular and linear strains
[jK, ~] = cosseroots.kinematics.splitstrain(jxi);

% Build matrices of quaternion ODE
[~, A_k] = quatmat([zeros(1, numel(s)) ; K]);
A_q = quatmat(Q);

% Matrix of Jacobians of solution with respect to initial values
jy0 = [ jQ , jr , jeta , jetadot ];
% Matrix of Jacobians of solution with respect to parameters (elastic
% coordinates)
jp  = [ jqe , jqedot, jqeddot ];
% Total Jacobian of system
jy = [ jy0 , jp ];

% Derivative of function with respect to state vector Y
%   Y = [ Q , R , ETA , ETADOT ]
A = [ ...
  ... % d / d Q       % 4 x 4
    1 / 2 * A_k ...
  ... % d / d r       % 4 x 3
  , z_4_3 ...
  ... % d / d eta     % 4 x 6
  , z_4_6 ...
  ... % d / d etadot  % 4 x 6
  , z_4_6 ...
];

% Derivative of function with respect initial values vector Y0
dfq_dy0 = z_4_19;
% Derivaitve of function with respect to parameters (elastic coordinates)
dfq_dp = [ ...
  ... % d / d qe      % 4 x nqe
    1 / 2 * A_q * [ zeros(1, nqe) ; jK ] ...
  ... % d / d qedot   % 4 x nqe
  , z_4_nqe ...
  ... % d / d qeddot  % 4 x nqe
  , z_4_nqe ...
];
b = [ dfq_dy0 , dfq_dp ];

% Scaling to take ODE boundary and rod length into account
A = L * A;
b = L * b;

% DJQDS = Q(___)
if nargout < 2
  % Compose right hand side of ODE
  A = A * jy(1:size(A,2),:) + b;

end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
