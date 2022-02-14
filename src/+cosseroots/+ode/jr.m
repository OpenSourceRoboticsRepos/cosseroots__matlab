function [A, b] = jr(rod, s, Q, r, xi, eta, xidot, etadot, xiddot, jQ, jr, jqe, jeta, jqedot, jetadot, jqeddot)%#codegen
%% JR Differential equation of positions with respect to path coordinate
%
% DJRDS = JR(ROD, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, JQ, JR, JQE, JETA,
% JQEDOT, JETADOT, JQEDDOT)
%
% Inputs:
%
%   ROD                     Description of argument ROD
% 
%   S                       Description of argument S
%
%   Q                       Description of argument Q
%
%   R                       Description of argument R
%
%   XI                      Description of argument XI
%
%   ETA                     Description of argument ETA
%
%   XIDOT                   Description of argument XIDOT
%
%   ETADOT                  Description of argument ETADOT
%
%   XIDDOT                  Description of argument XIDDOT
%
% Outputs:
%
%   DRDS                    Description of argument DRDS
%
%   A                       Description of argument A
%
%   B                       Description of argument B



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-14
% Changelog:
%   2022-02-14
%       * Fix incorrect stripping of dimensions in full system state Jacobian
%   2022-02-11
%       * Except quaternion Q to be normalized when calling this function
%       * Ensure quaternions are normalized before using them
%   2022-02-09
%       * Add support to return linear ODE matrices A and B
%       * Add support for Jacobian with respect to elastic coordinates
%   2022-02-07
%       * Initial release



%% Parse arguments

% JR(ROD, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, JQ, JR, JQE, JETA, JQEDOT, JETADOT, JQEDDOT)
narginchk(16, 16);

% JR(___)
% DJRDS = JR(___)
% [A, B] = JR(___)
nargoutchk(0, 2);



%% Algorithm

% Quick variables
L = rod.Length;
nqe = rod.NQe;
z_3_3   = zeros(3, 3);
z_3_6   = zeros(3, 6);
z_3_19  = zeros(3, 19);
z_3_nqe = zeros(3, nqe);

phi = cosseroots.basis(rod, s);
B = rod.B;

% Rotation matrix
R = quat2rotm(Q);
% Derivative of rotation matrix wrt to Quaternion
dR = quat2rotmjac(Q);

% Split strains into angular and linear strains
[~, G] = cosseroots.kinematics.splitstrain(xi);

% Jacobian of strains wrt elastic coordinates
jxi    = pagemult(B, phi);
% jxidot = pagemult(B, phi);

% Jacobian of angular and linear strains
[~, jG] = cosseroots.kinematics.splitstrain(jxi);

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
  ... % d / d Q       % 3 x 4
    permute(sum(dR .* permute(G, [2, 1, 3]), 2), [1, 3, 2]) ...
  ... % d / d r       % 3 x 3
  , z_3_3 ...
  ... % d / d eta     % 3 x 6
  , z_3_6 ...
  ... % d / d etadot  % 3 x 6
  , z_3_6 ...
];

% Derivative of function with respect initial values vector Y0
dfq_dy0 = z_3_19;
% Derivaitve of function with respect to parameters (elastic coordinates)
dfq_dp = [ ...
  ... % d / d qe      % 3 x nqe
    permute(pagemult(R, permute(jG, [1, 3, 2])), [1, 3, 2]) ...
  ... % d / d qedot   % 3 x nqe
  , z_3_nqe ...
  ... % d / d qeddot  % 3 x nqe
  , z_3_nqe ...
];
b = [ dfq_dy0 , dfq_dp ];

% Scaling to take ODE boundary and rod length into account
A = L * A;
b = L * b;

% DJRDS = JR(___)
if nargout < 2
  % Compose right hand side of ODE
  A = A * jy(1:size(A,2),:) + b;

end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
