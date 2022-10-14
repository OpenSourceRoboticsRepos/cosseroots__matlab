function tau = stepImpl(obj, q, qdot, qddot, fext)%#codegen
%% STEPIMPL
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
%   FEXT                    6xBx1 array of external forces acting on each body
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

% Robot tree object
robot = obj.Tree;

% Base configuration: always fixed
v0 = zeros(6, 1);
a0 = [ ...
  zeros(3, 1) ; ...
  -obj.Tree.Gravity ; ...
];

% Number of...
nb = robot.NumBody;

% Spatial transform from body parent(i) to body i
xJ = cell(1, nb);
% Spatial transform across joint i, in frame i
tJ = cell(1, nb);
% Spatial twists across joint i, in frame i
vJ = zeros(6, nb);
% Spatial twist velocities across joint i, in frame i
aJ = zeros(6, nb);

% Spatial transform from body i to base
Xtree = cell(1, nb);
% Spatial transform of body i
tB = cell(1, nb);
% Spatial twists of body i
vB = zeros(6, nb);
% Spatial twist velocities of body i
aB = zeros(6, nb);

% Spatial force on body i
f = zeros(6, nb);

% Initialize outputs
tau = zeros(size(qdot));

% required by codegen
for kb = 1:nb
  xJ{kb}    = eye(6, 6);
  tJ{kb}    = eye(4, 4);
  Xtree{kb} = eye(6, 6);
  tB{kb}    = eye(4, 4);
end

% Forward projection
for ib = 1:1:nb
  % Get joint's position and velocity maps
  a = robot.PositionMap(ib,:);
  b = robot.VelocityMap(ib,:);
  
  % Go through joint: i -> parent(i)
  [tJ{ib}, vJ(:,ib), aJ(:,ib)] = forward( ...
      robot.Body{ib}.Joint ...
    , q(a(1):a(2)) ...
    , qdot(b(1):b(2)) ...
    , qddot(b(1):b(2)) ...
  );
  
  % Parent index
  pid = robot.Parent(ib);
  
  % Parent is another body
  if pid > 0
    tP = tB{pid};
    xP = Xtree{pid};
    vP = vB(:,pid);
    aP = aB(:,pid);
    
  % Parent is base
  else
    tP = tformzeros();
    xP = eye(6, 6);
    vP = v0;
    aP = a0;
    
  end
  
  % Transformation: i -> parent(i) -> ... -> 0
  tB{ib} = tformmul(tP, tJ{ib});
  
  % Adjoint transformation: parent(i) -> i
  xJ{ib} = Ad(tform2inv(tJ{ib}));
  
  % Velocities of body
  vB(:,ib) = xJ{ib} * vP + ...
            + vJ(:,ib);
  
  % Accelerations of body
  aB(:,ib) = xJ{ib} * aP + ...
            + permute( ...
                pagemult( ...
                    ad(vB(:,ib)) ...
                  , permute( ...
                      vJ(:,ib) ...
                    , [1, 3, 2] ...
                  ) ...
                ) ...
              , [1, 3, 2] ...
            ) + ...
            + aJ(:,ib);
  aB(:,ib) = xJ{ib} * aP + ...
            + ad(vB(:,ib)) * vJ(:,ib) ...
            + aJ(:,ib);
  
  % Force transformation: 0 -> 1 -> ... -> parent(i) -> i
  Xtree{ib} = xP * Ad(tJ{ib});
  
  % Forces on body
  IB = robot.Body{ib}.SpatialInertiaMatrix;
  f(:,ib) = IB * aB(:,ib) + ...
          - permute( ...
              ad(vB(:,ib)) ...
            , [2, 1] ...
          ) * ( IB * vB(:,ib) ) + ...
          - permute( ...
              Xtree{ib} ...
            , [2, 1, 3] ...
          ) * fext(:,ib);
  
end

% Backward projection
for ib = nb:-1:1
  a = robot.PositionMap(ib,:);
  b = robot.VelocityMap(ib,:);
  
  % Get parent of body
  pid = robot.Parent(ib);
  
  % Project forces through the joint and its internal actuation
  [fpid , tau(b(1):b(2))] = backward( ...
      robot.Body{ib}.Joint ...
    , q(a(1):a(2)) ...
    , qdot(b(1):b(2)) ...
    , qddot(b(1):b(2)) ...
    , f(:,ib) ...
  );
  
  % Apply forces onto parent if body has a parent
  if pid > 0
    f(:,pid) = f(:,pid) + fpid;
    
  end
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
