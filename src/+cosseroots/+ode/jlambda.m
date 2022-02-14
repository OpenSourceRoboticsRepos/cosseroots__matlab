function [A, b] = jlambda(rod, s, Q, r, xi, eta, xidot, etadot, xiddot, l, jQ, jr, jqe, jeta, jqedot, jetadot, jqeddot, jl)%#codegen
%% JLAMBDA Differential equation of accelerations with respect to twists
%
% DJLAMBDADS = JLAMBDA(ROD, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, L, JQ, JR,
% JQE, JETA, JQEDOT, JETADOT, JQEDDOT, JL)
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
%   DJLAMBDADS              Description of argument DJLAMBDADS
%
%   A                       Description of argument A
%
%   B                       Description of argument B



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-14
% Changelog:
%   2022-02-14
%       * Replace homogeneous transformation matrices by their parameter vector.
%       This now makes use of `htp*` instead of `tform*` functions
%   2022-02-11
%       * Except quaternion Q to be normalized when calling this function
%       * Ensure quaternions are normalized before using them
%   2022-02-09
%       * Add support to return linear ODE matrices A and B
%       * Add support for Jacobian with respect to elastic coordinates
%   2022-02-07
%       * Initial release



%% Parse arguments

% JLAMBDA(ROD, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, L, JQ, JR, JQE, JETA, JQEDOT, JETADOT, JQEDDOT, JL)
narginchk(18, 18);

% JLAMBDA(___)
% DJLAMBDADS = JLAMBDA(___)
% [A, B] = JLAMBDA(___)
nargoutchk(0, 2);



%% Algorithm

% Quick variables
L = rod.Length;
M = rod.MassMatrix;
nqe = rod.NQe;
% e_6_6   = eye(6, 6);
z_6_3   = zeros(6, 3);
z_6_4   = zeros(6, 4);
z_6_6   = zeros(6, 6);
z_6_25  = zeros(6, 25);
z_6_nqe = zeros(6, nqe);
phi = cosseroots.basis(rod, s);
B = rod.B;

% Jacobian of strains wrt elastic coordinates
jxi    = pagemult(B, phi);
% jxidot = pagemult(B, phi);

% Jacobian of distributed forces
[~, jF] = cosseroots.forces.distributed(rod, s, htp(Q, r), eta);

% Matrix of Jacobians of solution with respect to initial values
jy0 = [ jQ , jr , jeta , jetadot , jl ];
% Matrix of Jacobians of solution with respect to parameters (elastic
% coordinates)
jp  = [ jqe , jqedot, jqeddot ];
% Total Jacobian of system
jy = [ jy0 , jp ];

% Derivative of function with respect to state vector
%   Y = [ Q , R , ETA , ETADOT , LAMBDA ]
A = [ ...
  ... % d / d Q       % 6 x 4
    -jF(:,0 + [1,2,3,4]) ...
  ... % d / d r       % 6 x 3
  , -jF(:,4 + [1,2,3]) ...
  ... % d / d eta     % 6 x 6
  , - permute(ady(eta), [2, 1]) * M ...
    - jF(:,4 + 3 + [1,2,3,4,5,6]) ...
  ... % d / d etadot  % 6 x 6
  , M ...
  ... % d / d lambda  % 6 x 6
  , permute(ady(xi), [2, 1, 3]) ...
];

% Derivative of function with respect initial values vector Y0
dfq_dy0 = z_6_25;
% Derivaitve of function with respect to parameters (elastic coordinates)
dfq_dp = [ ...
  ... % d / d qe      % 6 x nqe
    permute(pagemult(permute(ady(jxi), [2, 1, 3]), permute(l, [1, 3, 2])), [1, 3, 2]) ...
  ... % d / d qedot   % 6 x nqe
  , z_6_nqe ...
  ... % d / d qeddot  % 6 x nqe
  , z_6_nqe ...
] + ...
... % d / d eta
+ permute(pagemult(permute(-ady(jy(4+3+(1:6),:)), [2, 1, 3]), M * eta), [1, 3, 2]);
b = [ dfq_dy0 , dfq_dp ];

% Possibly remove any superfluous parts in the solution Jacobian
% yj(26:end,:) = [];
jy((size(A,2) + 1):end,:) = [];

% Scaling to take ODE boundary and rod length into account
A = L * A;
b = L * b;

% DJLAMBDADS = JLAMBDA(___)
if nargout < 2
  % Compose right hand side of ODE
  A = A * jy + b;

end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
