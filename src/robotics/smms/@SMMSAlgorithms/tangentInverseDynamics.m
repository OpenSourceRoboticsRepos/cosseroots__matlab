function [tau, dtau] = tangentInverseDynamics(robot, q, qdot, qddot, fext, vq, vqdot, vqddot, vfext)%#codegen
%% TANGENTINVERSEDYNAMICS
%
% Inputs:
%
%   OBJ                     InverseDynamicsBlock object.
% 
%   Q                       Px1 array of generalized joint positions.
% 
%   QDOT                    Vx1 array of generalized joint velocities.
% 
%   QDDOT                   Vx1 array of generalized joint accelerations.
% 
%   FEXT                    6xB array of external forces acting on each body
%                           expressed in base coordinates.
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
%   VFEXT                   6xDxB array of external forces acting on each body
%                           expressed in base coordinates.
%
% Outputs:
%
%   TAU                     6x1 array of actuation forces needed to achieve the
%                           given motion.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-10-12
% Changelog:
%   2022-10-12
%       * Initial release



%% Algorithm

% Number of...
nb = robot.NumBody;
nv = robot.VelocityNumber;

% Base configuration: always fixed
T0 = tformzeros();
X0 = Ad(T0);
v0 = zeros(6, 1);
a0 = [ ...
  zeros(3, 1) ; ...
  -robot.Gravity ; ...
];
% Base variation: always fixed
dT0 = zeros(6, nv);
dX0 = zeros(6, 6, nv);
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

% Spatial transform and variation from body i to base
 Xtree = Ad(tformzeros(nb));
dXtree = zeros(6, 6, nv, nb);
% Spatial transform and variation of body i
 tB = tformzeros(nb);
dtB = zeros(6, nv, nb);
% Spatial twists and variation of body i
 vB = zeros(6, nb);
dvB = zeros(6, nv, nb);
% Spatial twist velocities and variation of body i
 aB = zeros(6, nb);
daB = zeros(6, nv, nb);

% Spatial force and variation on body i
 f1 = zeros(6, nb);
df1 = zeros(6, nv, nb);
% Spatial forces and variation of each body on its parent (in parent frame)
 f0 = zeros(6, nb);
vf0 = zeros(6, nv, nb);

% Internal actuation and variation
 tau = zeros(size(qdot));
dtau = zeros(size(vqdot));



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
    tP = tB(:,:,pid);
    xP = Xtree(:,:,pid);
    vP = vB(:,pid);
    aP = aB(:,pid);
    
    dtP = dtB(:,:,pid);
    dxP = dXtree(:,:,:,pid);
    dvP = dvB(:,:,pid);
    daP = daB(:,:,pid);
    
  % Parent is base
  else
    tP = T0;
    xP = X0;
    vP = v0;
    aP = a0;
    
    dtP = dT0;
    dxP = dX0;
    dvP = dv0;
    daP = da0;
    
  end
  
  % Go through joint: i+ -> i-
  [tJ_l, vJ(:,ib), aJ(:,ib)] = forwardRNEA( ...
      robot.Body{ib}.Joint ...
    , { q(a(1):a(2)) , qdot(b(1):b(2)) , qddot(b(1):b(2)) } ...
  );
  
  % Transformation joint: i+ -> i- -> parent(i)
  tJ(:,:,ib) = tformmul(robot.Body{ib}.Joint.JointToParentTransform, tJ_l);
  
  % Transformation: i -> parent(i) -> ... -> 0
  tB(:,:,ib) = tformmul(tP, tJ(:,:,ib));
  
  % Adjoint transformation: parent(i) -> i
  xJ(:,:,ib) = Ad(tform2inv(tJ(:,:,ib)));
  
  % Velocities of body
  vB(:,ib) = xJ(:,:,ib) * vP + ...
            + vJ(:,ib);
  
  % Accelerations of body
  aB(:,ib) = xJ(:,:,ib) * aP + ...
            + ad(vB(:,ib)) * vJ(:,ib) ...
            + aJ(:,ib);
  
  % Force transformation: 0 -> 1 -> ... -> parent(i) -> i
  Xtree(:,:,ib) = xP * Ad(tJ(:,:,ib));
  
  % Spatial inertia of body as seen from the joint
  X_IB = Ad(robot.Body{ib}.Joint.JointToBodyTransform);
  IB   = transpose(X_IB) * robot.Body{ib}.SpatialInertiaMatrix * X_IB;
  
  % Inertial forces on joint
  f1(:,ib) = IB * aB(:,ib) + ...
          - permute( ...
              ad(vB(:,ib)) ...
            , [2, 1] ...
          ) * ( IB * vB(:,ib) ) + ...
          - permute( ...
              Xtree(:,:,ib) ...
            , [2, 1, 3] ...
          ) * fext(:,ib);
  
  % Go through joint's variation: i -> parent(i)
  [dtJ(:,:,ib), dvJ(:,:,ib), daJ(:,:,ib)] = tangentForwardRNEA( ...
      robot.Body{ib}.Joint ...
    , {  q(a(1):a(2))   ,  qdot(b(1):b(2))   ,  qddot(b(1):b(2))   } ...
    , { vq(b(1):b(2),:) , vqdot(b(1):b(2),:) , vqddot(b(1):b(2),:) } ...
  );
  
  % Variation of the body
  dtB(:,:,ib) = xJ(:,:,ib) * dtP + ...
                  + dtJ(:,:,ib);
  
  % Variation of adjoint/force transformation: parnet(i) -> i
  dxJ(:,:,:,ib) = pagemult(-ad(dtJ(:,:,ib)), xJ(:,:,ib));
  
  % Variation of adjoint/force transformation: 0 -> 1 -> ... -> parent(i) -> i
  dXtree(:,:,:,ib) = pagemult(dxP, Ad(tJ(:,:,ib))) + ...
                    + pagemult(xP * Ad(tJ(:,:,ib)), ad(dtJ(:,:,ib)));
  
  % Variation of body twists
  dvB(:,:,ib) = xJ(:,:,ib) * dvP + ...
                + permute(pagemult(dxJ(:,:,:,ib), vP), [1, 3, 2]) + ...
                + dvJ(:,:,ib);
  
  % Variation of body twist velocities
  daB(:,:,ib) = xJ(:,:,ib) * daP + ...
                + permute(pagemult(dxJ(:,:,:,ib), aP), [1, 3, 2]) + ...
                + permute(pagemult(ad(dvB(:,:,ib)), vJ(:,ib)), [1, 3, 2]) + ...
                + ad(vB(:,ib)) * dvJ(:,:,ib) + ...
                + daJ(:,:,ib);
  
  % Variation of body external forces
  df1(:,:,ib) = pagemult(IB, daB(:,:,ib)) + ...
              - ( ...
                  permute(pagemult(permute(ad(dvB(:,:,ib)), [2, 1, 3]), IB * vB(:,ib)), [1, 3, 2]) + ...
                + permute(ad(vB(:,ib)), [2, 1, 3]) * IB * dvB(:,:,ib) ...
              ) + ...
              - ( ...
                permute(pagemult(permute(dXtree(:,:,:,ib), [2, 1, 3]), fext(:,ib)), [1, 3, 2]) + ...
                + permute(Xtree(:,:,ib), [2, 1, 3]) * vfext(:,:,ib) ...
              );
  
end


%% Backward Reconstruction and Variation

% From tip to base
for ib = nb:-1:1
  a = robot.PositionMap(ib,:);
  b = robot.VelocityMap(ib,:);
  
  % Get parent of body
  pid = robot.Parent(ib);
  
  % Project forces through the joint and its internal actuation
  [f0(:,ib), tau(b(1):b(2))] = backwardRNEA( ...
      robot.Body{ib}.Joint ...
    , { tB(:,:,ib)   , vB(:,ib)        , aB(:,ib)         } ...
    , { q(a(1):a(2)) , qdot(b(1):b(2)) , qddot(b(1):b(2)) } ...
    , f1(:,ib) ...
  );
  [vf0(:,:,ib), dtau(b(1):b(2),:)] = tangentBackwardRNEA( ...
      robot.Body{ib}.Joint ...
    , { tB(:,:,ib)   , vB(:,ib)        , aB(:,ib)         } ...
    , { q(a(1):a(2)) , qdot(b(1):b(2)) , qddot(b(1):b(2)) } ...
    , f1(:,ib) ...
    , { dtB(:,:,ib)     , dvB(:,:,ib)        , daB(:,:,ib)         } ...
    , { vq(b(1):b(2),:) , vqdot(b(1):b(2),:) , vqddot(b(1):b(2),:) } ...
    , df1(:,:,ib) ...
  );
  
  % Apply forces onto parent if body has a parent
  if pid > 0
     f1(:,pid)   =  f1(:,pid) + ...
                    + f0(:,ib);
%                     + permute(Ad(robot.Body{ib}.Joint.ParentToJointTransform), [2, 1, 3]) * f0(:,ib);
    df1(:,:,pid) = df1(:,:,pid) + ....
                    + vf0(:,:,ib);
%                     + permute(Ad(robot.Body{ib}.Joint.ParentToJointTransform), [2, 1, 3]) * vf0(:,:,ib);
    
  end
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
