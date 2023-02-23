function [Tb, Vb, Ab, dTb, dVb, dAb] = tangentForwardRNEA(robot, q, qdot, qddot, vq, vqdot, vqddot)%#codegen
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
A0 = X0 * [ ...
     zeros(3, 1)   ; ...
    -robot.Gravity ; ...
  ];

% Base variation: always fixed
dT0 = zeros(6, nv);
dv0 = zeros(6, nv);
da0 = zeros(6, nv);

% Spatial transform and variation across joint i, in frame i
 tJ = tformzeros(nb);
dtJ = zeros(6, nv, nb);
% Spatial transform and variation from body parent(i) to body i
 xJ  = Ad(tJ);
dxJ = zeros(6, 6, nv, nb);
% Spatial twists and variation across joint i, in frame i
 vJ = zeros(6, nb);
dvJ = zeros(6, nv, nb);
% Spatial twist and variation velocities across joint i, in frame i
 aJ = zeros(6, nb);
daJ = zeros(6, nv, nb);

% Spatial transform and variation of body i
 Tb = tformzeros(nb);
dTb = zeros(6, nv, nb);
% Spatial twists and variation of body i
 Vb = zeros(6, nb);
dVb = zeros(6, nv, nb);
% Spatial twist velocities and variation of body i
 Ab = zeros(6, nb);
dAb = zeros(6, nv, nb);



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
    tP = Tb(:,:,pid);
    vP = Vb(:,pid);
    aP = Ab(:,pid);
    
    dtP = dTb(:,:,pid);
    dvP = dVb(:,:,pid);
    daP = dAb(:,:,pid);
    
  % Parent is base
  else
    tP = T0;
    vP = v0;
    aP = a0;
    
    dtP = dT0;
    dvP = dv0;
    daP = da0;
    
  end
  
  % Go through joint: i+ -> i-
  [tJ(:,:,ib), vJ(:,ib), aJ(:,ib)] = forwardRNEA( ...
      robot.Body{ib}.Joint ...
    , { q(a(1):a(2)) , qdot(b(1):b(2)) , qddot(b(1):b(2)) } ...
  );
  
  % Go from joint to parent: i- -> parent(i)
  tJ(:,:,ib) = tformmul(robot.Body{ib}.Joint.JointToParentTransform, tJ(:,:,ib));
  
  % Transformation: i -> parent(i) -> ... -> 0
  Tb(:,:,ib) = tformmul(tP, tJ(:,:,ib));
  
  % Adjoint transformation: parent(i) -> i
  xJ(:,:,ib) = Ad(tform2inv(tJ(:,:,ib)));
  
  % Twists of body
  Vb(:,ib) = xJ(:,:,ib) * vP + ...
            + vJ(:,ib);
  
  % Twist velocities of body
  Ab(:,ib) = xJ(:,:,ib) * aP + ...
            + ad(Vb(:,ib)) * vJ(:,ib) ...
            + aJ(:,ib);
  
  %%%
  % Variation of kinematics
  %%%
  
  % Go through joint's variation: i -> parent(i)
  [dtJ(:,:,ib), dvJ(:,:,ib), daJ(:,:,ib)] = tangentForwardRNEA( ...
      robot.Body{ib}.Joint ...
    , {  q(a(1):a(2))   ,  qdot(b(1):b(2))   ,  qddot(b(1):b(2))   } ...
    , { vq(b(1):b(2),:) , vqdot(b(1):b(2),:) , vqddot(b(1):b(2),:) } ...
  );
  
  % Variation of adjoint transformation
  dxJ(:,:,:,ib) = pagemult(-ad(dtJ(:,:,ib)), xJ(:,:,ib));
  
  % Variation of transformation
  dTb(:,:,ib) = xJ(:,:,ib) * dtP + ...
                + dtJ(:,:,ib);
  
  % Varation of twists of body
  dVb(:,:,ib) = xJ(:,:,ib) * dvP + permute(pagemult(dxJ(:,:,:,ib), vP), [1, 3, 2]) + ...
                + dvJ(:,:,ib);
  
  % Variation of twist velocities of body
  dAb(:,:,ib) = xJ(:,:,ib) * daP + permute(pagemult(dxJ(:,:,:,ib), aP), [1, 3, 2]) + ...
                - ad(vJ(:,ib)) * dVb(:,:,ib) + ad(Vb(:,ib)) * dvJ(:,:,ib) + ...
                + daJ(:,:,ib);
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
