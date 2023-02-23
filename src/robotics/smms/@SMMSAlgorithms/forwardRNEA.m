function [Tb, Vb, Ab] = forwardRNEA(robot, q, qdot, qddot)%#codegen
%% FORWARDRNEA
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
% Outputs:
%
%   TB                      4x4xB array of homogeneous transformation matrices
%                           of each body.
%
%   VB                      6xB array of twists of each body.
%
%   AB                      6xB array of twist velocities of each body.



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

% Spatial transform of body i
Tb = tformzeros(nb);
% Spatial twists of body i
Vb = zeros(6, nb);
% Spatial twist velocities of body i
Ab = zeros(6, nb);

% Forward projection
for ib = 1:nb
  a = robot.PositionMap(ib,:);
  b = robot.VelocityMap(ib,:);
  
  % Parent index
  pid = robot.Parent(ib);
  
  % Parent is another body
  if pid > 0
    Tp = Tb(:,:,pid);
    Vp = Vb(:,pid);
    Ap = Ab(:,pid);
    
  % Parent is base
  else
    Tp = T0;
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
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
