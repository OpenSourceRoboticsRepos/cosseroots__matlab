function [tB, vB, aB] = stepImpl(obj, q, qdot, qddot)%#codegen
%% STEPIMPL
%
% Inputs:
%
%   OBJ                     InverseDynamicsBlock object.
% 
%   Q                       PxN array of generalized joint positions.
% 
%   QDOT                    VxN array of generalized joint velocities.
% 
%   QDDOT                   VxN array of generalized joint accelerations.
% 
% Outputs:
%
%   TB                      4x4xBxN array of homogeneous transformation matrices
%                           of each body.
%
%   VB                      6xBxN array of twists of each body.
%
%   AB                      6xBxN array of twist velocities of each body.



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
a0 = [ zeros(3, 1) ; -obj.Tree.Gravity ];

nb = robot.NumBody;

% Spatial transform from body parent(i) to body i
xJ = cell(1, nb);
% Spatial transform across joint i, in frame i
tJ = cell(1, nb);
% Spatial twists across joint i, in frame i
vJ = zeros(6, nb);
% Spatial twist velocities across joint i, in frame i
aJ = zeros(6, nb);

% Spatial transform of body i
tB = cell(1, nb);
% Spatial twists of body i
vB = zeros(6, nb);
% Spatial twist velocities of body i
aB = zeros(6, nb);

% Required by codegen
for kb = 1:nb
  tB{kb} = tformzeros();
  xJ{kb} = eye(6, 6);
end

% Forward projection
for ib = 1:nb
  a = robot.PositionMap(ib,:);
  b = robot.VelocityMap(ib,:);
  
  % Go through joint: parent(i) -> i
  [tJ{ib}, vJ(:,ib), aJ(:,ib)] = forward(robot.Body{ib}.Joint, q(a(1):a(2)), qdot(b(1):b(2)), qddot(b(1):b(2)));
  
  % Parent index
  pid = robot.Parent(ib);
  
  % Parent is another body
  if pid > 0
    tP = tB{pid};
    vP = vB(:,pid);
    aP = aB(:,pid);
    
  % Parent is base
  else
    tP = tformzeros();
    vP = v0;
    aP = a0;
    
  end
  
  % Transformation: 0 -> 1 -> ... -> parent(i) -> i
  tB{ib}   = tformmul(tP, tJ{ib});
  
  % Adjoint transformation: i -> parent(i)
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
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
