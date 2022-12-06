function tau = inverseDynamics(robot, q, qdot, qddot, fext)%#codegen
%% STEPIMPL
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
%   FEXT                    6xB array of external forces acting on each body
%                           expressed in base coordinates.
%
% Outputs:
%
%   TAU                     Vx1 array of actuation forces needed to achieve the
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

% Base configuration: always fixed
T0 = robot.Ground.T0;
X0 = Ad(T0);
v0 = X0 * zeros(6, 1);
a0 = X0 * [ ...
  zeros(3, 1) ; ...
  -robot.Gravity ; ...
];

% Spatial transform across joint i, in frame i
tJ = tformzeros(nb);
% Spatial transform from body parent(i) to body i
xJ = Ad(tJ);
% Spatial twists across joint i, in frame i
vJ = zeros(6, nb);
% Spatial twist velocities across joint i, in frame i
aJ = zeros(6, nb);

% Spatial transform from body i to base
Xtree = Ad(tformzeros(nb));
% Spatial transform of body i
tB = tformzeros(nb);
% Spatial twists of body i
vB = zeros(6, nb);
% Spatial twist velocities of body i
aB = zeros(6, nb);

% Spatial forces: body i -> joint i
f1 = zeros(6, nb);
% Spatial forces joint i -> parent(i)
f0 = zeros(6, nb);

% Initialize outputs
tau = zeros(size(qdot));



%% Forward Projection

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
    
  % Parent is base
  else
    tP = T0;
    xP = X0;
    vP = v0;
    aP = a0;
    
  end
  
  % Go through joint: i+ -> i-
  [tJ(:,:,ib), vJ(:,ib), aJ(:,ib)] = forwardRNEA( ...
      robot.Body{ib}.Joint ...
    , { q(a(1):a(2)) , qdot(b(1):b(2)) , qddot(b(1):b(2)) } ...
  );
  
  % Go from joint to parent: i- -> parent(i)
  tJ(:,:,ib) = tformmul(robot.Body{ib}.Joint.JointToParentTransform, tJ(:,:,ib));
  
  % Transformation: i -> parent(i) -> ... -> 0
  tB(:,:,ib) = tformmul(tP, tJ(:,:,ib));
  
  % Adjoint transformation: parent(i) -> i
  xJ(:,:,ib) = Ad(tform2inv(tJ(:,:,ib)));
  
  % Twists of body
  vB(:,ib) = xJ(:,:,ib) * vP + ...
            + vJ(:,ib);
  
  % Twist velocities of body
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
            , [2, 1, 3] ...
          ) * ( IB * vB(:,ib) ) + ...
          - permute( ...
              Xtree(:,:,ib) ...
            , [2, 1, 3] ...
          ) * fext(:,ib);
  
end



%% Backward Projection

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
  
  % Apply forces onto parent if body has a parent
  if pid > 0
    % Transform forces of child joint's left side onto parent joint
    X_pid   = permute(Ad(robot.Body{ib}.Joint.ParentToJointTransform), [2, 1, 3]);
    f0_pid  = X_pid *  f0(:,ib);
    
     f1(:,pid)   =  f1(:,pid) + ...
                    + f0_pid;
    
  end
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
