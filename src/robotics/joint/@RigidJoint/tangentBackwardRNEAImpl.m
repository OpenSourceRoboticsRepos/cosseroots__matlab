function [vF0, vQa] = tangentBackwardRNEAImpl(obj, x1, xq, F1, vx1, vxq, vF1)%#codegen
%% TANGENTBACKWARDRNEAIMPL Tangent of a rigid joint's backwards projection
%
% Inputs:
%
%   OBJ                     RigidJoint object.
% 
%   Q                       PxN array of generalized joint positions.
% 
%   QDOT                    VxN array of generalized joint velocities.
% 
%   QDDOT                   VxN array of generalized joint accelerations.
% 
%   F1                      6xN array of forces acting on the joint's right side
%                           i.e., its succeeding body's side.
% 
%   VQ                      VxMxN array of variation of generalized joint
%                           positions.
% 
%   VQDOT                   VxMxN array of variation of generalized joint
%                           velocitites.
% 
%   VQDDOT                  VxMxN array of variation of generalized joint
%                           accelerations.
% 
%   VF1                     6xVxN array of variation of forces acting on the
%                           joint's right side i.e., its succeeding body's side.
%
% Outputs:
%
%   VF0                     6xMxN array of variation of joint transmitted forces
%                           onto the parent body expressed in the parent's body.
% 
%   VQA                     VxMxN array of variation of generalized joint
%                           acutation forces.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-10-07
% Changelog:
%   2022-10-07
%     * Initial release



%% Parse arguments

% TANGENTBACKWARDRNEAIMPL(OBJ, X1, XQ, F1, VX1, VQ1, VF1)
narginchk(7, 7);

% TANGENTBACKWARDRNEAIMPL(___)
% VF0 = TANGENTBACKWARDRNEAIMPL(___)
% [VF0, VQA] = TANGENTBACKWARDRNEAIMPL(___)
nargoutchk(0, 2);



%% Algorithm

% Split state into displacement, velocity, acceleration
[ q,  qdot,  qddot] = deal(xq{:});
[vq, vqdot, vqddot] = deal(vxq{:});

% Get model information of joint
S     = obj.MotionSubspace;

% Transformation of joint
T    = tform(obj, q);
Tinv = tform2inv(T);

% Variation of geometric transformation
vzeta = S * vq;

% Ajoint force transformation
 XJ = Ad(Tinv);
vXJ = pagemult(-ad(vzeta), Ad(Tinv));

% Variation of force transmitted by joint
vF0 =   permute(pagemult(permute(vXJ, [2, 1, 3]), F1), [1, 3, 2]) + ...
      + permute( XJ, [2, 1, 3]) * vF1;

% Variation of internal actuation of joint
vQa = transpose(S) * vF1;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
