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
T0 = robot.Ground.T;
X0 = Ad(tform2inv(T0));
V0 = zeros(6, 1);
A0 = X0 * [ ...
     zeros(3, 1)   ; ...
    -robot.Gravity ; ...
  ];

% Spatial transform across joint i, in frame i
Tj = tformzeros(nb);
% Spatial transform from body parent(i) to body i
Xj = Ad(Tj);
% Spatial twists across joint i, in frame i
Vj = zeros(6, nb);
% Spatial twist velocities across joint i, in frame i
Aj = zeros(6, nb);

% Spatial transform from body i to base
Xtree = Ad(tformzeros(nb));
% Spatial transform of body i
Tb = tformzeros(nb);
% Spatial twists of body i
Vb = zeros(6, nb);
% Spatial twist velocities of body i
Ab = zeros(6, nb);

% Spatial forces: body i -> joint i
F1 = zeros(6, nb);
% Spatial forces joint i -> parent(i)
F0 = zeros(6, nb);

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
    Tp = Tb(:,:,pid);
    Xp = Xtree(:,:,pid);
    Vp = Vb(:,pid);
    Ap = Ab(:,pid);
    
  % Parent is base
  else
    Tp = T0;
    Xp = X0;
    Vp = V0;
    Ap = A0;
    
  end
  
  % Go through joint: i+ -> i-
  [Tj(:,:,ib), Vj(:,ib), Aj(:,ib)] = forwardRNEA( ...
      robot.Body{ib}.Joint ...
    , { q(a(1):a(2)) , qdot(b(1):b(2)) , qddot(b(1):b(2)) } ...
  );
  
  % Go from joint to parent: i- -> parent(i)
  Tj(:,:,ib) = tformmul(robot.Body{ib}.Joint.JointToParentTransform, Tj(:,:,ib));
  
  % Transformation: i -> parent(i) -> ... -> 0
  Tb(:,:,ib) = tformmul(Tp, Tj(:,:,ib));
  
  % Adjoint transformation: parent(i) -> i
  Xj(:,:,ib) = Ad(tform2inv(Tj(:,:,ib)));
  
  % Twists of body
  Vb(:,ib) = Xj(:,:,ib) * Vp + ...
            + Vj(:,ib);
  
  % Twist velocities of body
  Ab(:,ib) = Xj(:,:,ib) * Ap + ...
            + ad(Vb(:,ib)) * Vj(:,ib) ...
            + Aj(:,ib);
  
  % Force transformation: 0 -> 1 -> ... -> parent(i) -> i
  Xtree(:,:,ib) = Xp * Ad(Tj(:,:,ib));
  
  % Spatial inertia of body as seen from the joint
  X_IB = Ad(robot.Body{ib}.Joint.JointToBodyTransform);
  IB   = transpose(X_IB) * robot.Body{ib}.SpatialInertiaMatrix * X_IB;
  
  % Inertial forces on joint
  F1(:,ib) = IB * Ab(:,ib) + ...
          - permute( ...
              ad(Vb(:,ib)) ...
            , [2, 1, 3] ...
          ) * ( IB * Vb(:,ib) ) + ...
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
  [F0(:,ib), tau(b(1):b(2))] = backwardRNEA( ...
      robot.Body{ib}.Joint ...
    , { Tb(:,:,ib)   , Vb(:,ib)        , Ab(:,ib)         } ...
    , { q(a(1):a(2)) , qdot(b(1):b(2)) , qddot(b(1):b(2)) } ...
    , F1(:,ib) ...
  );
  
  % Apply forces onto parent if body has a parent
  if pid > 0
    % Transform forces of child joint's left side onto parent joint
    X_pid   = permute(Ad(robot.Body{ib}.Joint.ParentToJointTransform), [2, 1, 3]);
     F1(:,pid)   =  F1(:,pid) + ...
                    + X_pid *  F0(:,ib);
    
  end
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
