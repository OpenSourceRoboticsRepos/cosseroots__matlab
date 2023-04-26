function [F0, Qa, vF0, vQa] = tangentBackwardRNEAImpl(obj, x1, xq, F1, vx1, vxq, vF1)%#codegen
%% TANGENTBACKWARDRNEAIMPL Tangent of a rigid joint's backwards projection
%
% Inputs:
% 
%   JOINT                   Joint object.
%
%   X1                      X1 = { T1 , ETA1 , ETA1DOT }
%
%   XQ                      XQ = {  Q , QDOT , QDDOT   }
%
%   F1                      F1
%
%   VX1                     VX1 = { VZETA1 , VETA1 , VETA1DOT }
%
%   VXQ                     VXQ = { VQ     , VQDOT , VQDDOT   }
%
%   VF1                     VF1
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



%% Parse Arguments

% % Distal rigid body state
% T1      = x1{1};
% eta1    = x1{2};
% eta1dot = x1{3};
% Joint state
q       = xq{1};
% qdot    = xq{2};
% qddot   = xq{3};

% % Distal rigid body variation
% vzeta1   = vx1{1};
% veta1    = vx1{2};
% veta1dot = vx1{3};
% % Joint state variation
% vq       = vxq{1};
% vqdot    = vxq{2};
% vqddot   = vxq{3};



%% Algorithm

% Get model information of joint
S     = obj.MotionSubspace;

% Variation of geometric transformation
vzeta = S * vq;

% Adjoint/force transformation of joint: j+ -> j-
 XJ = Ad(tform2inv(tform(obj, q)));
vXJ = pagemult(ad(vzeta), XJ);

% Force projected through
F0 = permute(pagemult(permute(XJ, [2, 1, 3]), permute(F1, [1, 3, 2])), [1, 3, 2]);
% Internal actuation force
Qa = transpose(obj.MotionSubspace) * F1;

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
