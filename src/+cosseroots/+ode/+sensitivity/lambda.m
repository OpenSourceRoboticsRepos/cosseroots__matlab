function [A, b] = lambda(rod, t, s, Q, r, xi, eta, xidot, etadot, xiddot, l, jQ, jr, jqe, jeta, jqedot, jetadot, jqeddot, jl)%#codegen
%% LAMBDA Differential equation of accelerations with respect to twists
%
% DJLAMBDADS = LAMBDA(ROD, T, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, L, JQ,
% JR, JQE, JETA, JQEDOT, JETADOT, JQEDDOT, JL)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate JLAMBDA ODE.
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
%   DJLAMBDADS              Description of argument DJLAMBDADS
%
%   A                       6x25xN array of linear form of the ODE.
%
%   B                       6xN vector of linear form of the ODE.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-04-21
% Changelog:
%   2022-04-21
%       * Move function into subpackage `cosseroots.ode.sensitivity`
%       * Rename function to `LAMBDA`
%   2022-03-14
%       * Add argument `T`
%   2022-03-11
%       * Replace all occurences of `HTP*` with `TFORM*` to stay consistent with
%       MATLAB's robotics toolbox
%   2022-03-01
%       * Update H1 documentation
%   2022-02-14
%       * Fix incorrect stripping of dimensions in full system state Jacobian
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

% LAMBDA(ROD, T, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, L, JQ, JR, JQE, JETA, JQEDOT, JETADOT, JQEDDOT, JL)
narginchk(19, 19);

% LAMBDA(___)
% DJLAMBDADS = LAMBDA(___)
% [A, B] = LAMBDA(___)
nargoutchk(0, 2);



%% Algorithm

% Quick variables
ns = numel(s);
L = rod.Length;
M = rod.SpatialInertiaMatrix;
nqe = rod.NQe;
% e_6_6   = eye(6, 6);
z_6_3   = zeros(6, 3);
% z_6_4   = zeros(6, 4);
% z_6_6   = zeros(6, 6);
z_6_25  = zeros(6, 25);
z_6_nqe = zeros(6, nqe);
phi = cosseroots.basis(rod, s);
B = rod.B;

% Jacobian of strains wrt elastic coordinates
jxi    = pagemult(B, phi);
% jxidot = pagemult(B, phi);

% Distributed forces to calculate their Jacobian
fd = cosseroots.forces.distributed(rod, t, s, tform(Q, r), eta);
gfd = quat2tform(Q);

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
    ... -jfd(:,0 + [1,2,3,4]) ...
    -permute(pagemult(permute(adg(cat(1, cat(2, quat2rotmjac(tform2quat(gfd)), zeros(3, 1, 4)), cat(2, zeros(1, 3, 4), ones(1, 1, 4)))), [2, 1, 3]), fd), [1, 3, 2]) ...
  ... % d / d r       % 6 x 3
  , z_6_3 ... -jfd(:,4 + [1,2,3]) ...
  ... % d / d eta     % 6 x 6
  , -permute(ady(eta), [2, 1]) * M ...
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
]; % d / d eta

b = [ dfq_dy0 , dfq_dp ] + permute(pagemult(permute(-ady(jy(4+3+[1,2,3,4,5,6],:)), [2, 1, 3]), M * eta), [1, 3, 2]);

% Scaling to take ODE boundary and rod length into account
A = L * A;
b = L * b;

% DJLAMBDADS = LAMBDA(___)
if nargout < 2
  % Compose right hand side of ODE
  A = A * jy(1:size(A,2),:) + b;

end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
