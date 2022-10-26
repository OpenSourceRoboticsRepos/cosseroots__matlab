function [jT, jeta, jetadot] = jacobian_SO3xR32SE3(T, eta, etadot, nu, pos2vel, pos2acc)
%% JACOBIAN_SO3XR32SE3 Calculate variation on SO(3) x IR(3)
%
% [JT, JETA, JETADOT] = JACOBIAN_SO3XR32SE3(G, ETA, ETADOT, NU, POS2VEL, POS2ACC)
%
% Inputs:
%
%   T                       4x4xN array of homogeneous transformation matrices.
% 
%   ETA                     6xN array of twists.
% 
%   ETADOT                  6xN array of accelerations.
% 
%   NU                      6xN array of variations in [ SO(3) , R(3) ].
%
%   POS2VEL                 Scalar scaling factor to convert position update NU
%                           to velocity update DNU;
%
%   POS2ACC                 Scalar scaling factor to convert position update NU
%                           to acceleration update DDNU.
%
% Outputs:
%
%   VG                      6x6xN array of Jacobians of configuration
%                           transformations from SO(3)xIR(3) to SE(3).
% 
%   VETA                    6x6xN array of Jacobians of twist transformations
%                           from SO(3)xIR(3) to SE(3).
% 
%   VETADOT                 6x6xN array of Jacobians of acceleration
%                           transformations from SO(3)xIR(3) to SE(3).



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-10-26
% Changelog:
%   2022-10-26
%       * Initial release in v2



%% Parse arguments

% JACOBIAN_SO3XR32SE3(T, ETA, ETADOT, NU, POS2VEL, POS2ACC)
narginchk(6, 6);

% [JT, JETA, JETADOT] = JACOBIAN_SO3XR32SE3(___)
nargoutchk(3, 3);



%% Algorithm

% Count states
nn = size(T, 3);

% Pre-allocated variables
e_3_3_nn = repmat(eye(3, 3), 1, 1, nn);

% Get rotation matrix and its transpose
R  = tform2rotm(T);
Rt = permute(R, [2, 1, 3]);

% Extract angular and linear velocities and accelerations
[O, V]    = twist2cart(eta);
[~, Vdot] = twist2cart(etadot);

% Pre-calculate some skew-symmetric matrices
O_skew = vec2skew(O);
V_skew = vec2skew(V);
A_skew = vec2skew(Vdot + permute(pagemult(O_skew, permute(V, [1, 3, 2])), [1, 3, 2]));

% Get rotation vector
Th  = nu([1,2,3],:);
% And its associated rotation matrix
TTh = tSO3(Th);

% Jacobian of position mapping
jT = zeros(6, 6, nn);
jT([1,2,3],[1,2,3],:) = TTh;
jT([4,5,6],[4,5,6],:) = Rt;

% Jacobian of velocity mapping
jeta = zeros(6, 6, nn);
jeta([1,2,3],[1,2,3],:) = pos2vel .* e_3_3_nn;
jeta([4,5,6],[1,2,3],:) = pagemult(V_skew, TTh);
jeta([4,5,6],[4,5,6],:) = pos2vel .* Rt;

% Jacobian of acceleration mapping
jetadot = zeros(6, 6, nn);
jetadot([1,2,3],[1,2,3],:) = pos2acc .* e_3_3_nn;
jetadot([4,5,6],[1,2,3],:) = ( ...
  pagemult(A_skew - pagemult(O_skew, V_skew), TTh) + ...
  + pos2vel .* V_skew ...
);
jetadot([4,5,6],[4,5,6],:) = pagemult(pos2acc .* e_3_3_nn - pos2vel .* O_skew, Rt);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
