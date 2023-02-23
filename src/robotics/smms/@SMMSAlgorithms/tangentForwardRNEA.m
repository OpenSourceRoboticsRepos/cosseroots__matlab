function [T, V, Vdot, dZ, dV, dVdot] = tangentForwardRNEA(robot, q, qdot, qddot, vq, vqdot, vqddot)%#codegen
%% TANGENTFORWARDRNEA
%
% Inputs:
%
%   ROBOT                   SMMS robot object.
% 
%   Q                       Px1 array of generalized joint positions.
% 
%   QDOT                    Vx1 array of generalized joint velocities.
% 
%   QDDOT                   Vx1 array of generalized joint accelerations.
% 
%   VQ                      PxD array of variation of generalized joint
%                           positions.
% 
%   VQDOT                   VxD array of variation of generalized joint
%                           velocities.
% 
%   VQDDOT                  VxD array of variation of generalized joint
%                           accelerations.
% 
% Outputs:
%
%   TB                      4x4xB array of homogeneous transformation matrices
%                           of each body.
%
%   VB                      6xB array of twists of each body.
%
%   AB                      6xB array of twist velocities of each body.
%
%   VTV                     6xVxB array of variation of homogeneous
%                           transformation matrices of each body.
%
%   VVB                     6xVxB array of variation of twists of each body.
%
%   VAB                     6xVxB array of variation of twist velocities of each
%                           body.




%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2023-01-30
% Changelog:
%   2023-01-30
%       * Initial release



%% Algorithm

% Number of...
nb = robot.NumBody;
nv = size(vq, 2);

% Base configuration: always fixed
T0 = robot.Ground.T;
X0 = Ad(tform2inv(T0));
V0 = zeros(6, 1);
Vdot0 = X0 * [ ...
     zeros(3, 1)   ; ...
    -robot.Gravity ; ...
  ];

% Base variation: always fixed
dT0 = zeros(6, nv);
dV0 = zeros(6, nv);
dVdot0 = zeros(6, nv);

% Spatial transform and variation across joint i, in frame i
 TJ = tformzeros(nb);
dTJ = zeros(6, nv, nb);
% Spatial transform and variation from body parent(i) to body i
 XJ  = Ad(TJ);
dXJ = zeros(6, 6, nv, nb);
% Spatial twists and variation across joint i, in frame i
 VJ = zeros(6, nb);
dVJ = zeros(6, nv, nb);
% Spatial twist and variation velocities across joint i, in frame i
 VdotJ = zeros(6, nb);
dVdotJ = zeros(6, nv, nb);

% Spatial transform and variation of body i
 T = tformzeros(nb);
dZ = zeros(6, nv, nb);
% Spatial twists and variation of body i
 V = zeros(6, nb);
dV = zeros(6, nv, nb);
% Spatial twist velocities and variation of body i
 Vdot = zeros(6, nb);
dVdot = zeros(6, nv, nb);



%% Forward Reconstruction and Variation

% From base to tip
for ib = 1:1:nb
  % Get joint's position and velocity maps
  a = robot.PositionMap(ib,:);
  b = robot.VelocityMap(ib,:);
  
  % Parent index
  pid = robot.Parent(ib);
  
  % Parent is another body
  if pid > 0
    TP    = T(:,:,pid);
    VP    = V(:,pid);
    VPdot = Vdot(:,pid);
    
    dTP    = dZ(:,:,pid);
    dVP    = dV(:,:,pid);
    dVdotP = dVdot(:,:,pid);
    
  % Parent is base
  else
    TP    = T0;
    VP    = V0;
    VPdot = Vdot0;
    
    dTP    = dT0;
    dVP    = dV0;
    dVdotP = dVdot0;
    
  end
  
  % Go through joint: i+ -> i-
  [ TJ(:,:,ib) , VJ(:,ib) , VdotJ(:,ib) ] = forwardRNEA( ...
      robot.Body{ib}.Joint ...
    , { q(a(1):a(2)) , qdot(b(1):b(2)) , qddot(b(1):b(2)) } ...
  );
  
  % Go from joint to parent: i- -> parent(i)
  TJ(:,:,ib) = tformmul(robot.Body{ib}.Joint.JointToParentTransform, TJ(:,:,ib));
  
  % Transformation: i -> parent(i) -> ... -> 0
  T(:,:,ib) = tformmul(TP, TJ(:,:,ib));
  
  % Adjoint transformation: parent(i) -> i
  XJ(:,:,ib) = Ad(tform2inv(TJ(:,:,ib)));
  
  % Twists of body
  V(:,ib) = XJ(:,:,ib) * VP + ...
            + VJ(:,ib);
  
  % Twist velocities of body
  Vdot(:,ib) = XJ(:,:,ib) * VPdot + ...
              + ad(V(:,ib)) * VJ(:,ib) ...
              + VdotJ(:,ib);
  
  %%%
  % Variation of kinematics
  %%%
  
  % Go through joint's variation: i -> parent(i)
  [ dTJ(:,:,ib) , dVJ(:,:,ib) , dVdotJ(:,:,ib) ] = tangentForwardRNEA( ...
      robot.Body{ib}.Joint ...
    , {  q(a(1):a(2))   ,  qdot(b(1):b(2))   ,  qddot(b(1):b(2))   } ...
    , { vq(b(1):b(2),:) , vqdot(b(1):b(2),:) , vqddot(b(1):b(2),:) } ...
  );
  
  % Variation of adjoint transformation
  dXJ(:,:,:,ib) = pagemult(-ad(dTJ(:,:,ib)), XJ(:,:,ib));
  
  % Variation of transformation
  dZ(:,:,ib) = XJ(:,:,ib) * dTP + ...
                + dTJ(:,:,ib);
  
  % Varation of twists of body
  dV(:,:,ib) = XJ(:,:,ib) * dVP + permute(pagemult(dXJ(:,:,:,ib), VP), [1, 3, 2]) + ...
                + dVJ(:,:,ib);
  
  % Variation of twist velocities of body
  dVdot(:,:,ib) = XJ(:,:,ib) * dVdotP + permute(pagemult(dXJ(:,:,:,ib), VPdot), [1, 3, 2]) + ...
                  - ad(VJ(:,ib)) * dV(:,:,ib) + ad(V(:,ib)) * dVJ(:,:,ib) + ...
                  + dVdotJ(:,:,ib);
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
