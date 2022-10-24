function [F0, Qa] = backwardRNEAImpl(obj, x1, xq, F1)%#codegen
%% BACKWARDRNEAIMPL Backward projection of a rigid joint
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
% Outputs:
%
%   F0                      6xN array of joint transmitted forces onto the
%                           parent body expressed in the parent's body.
% 
%   QA                      VxN array of generalized joint acutation forces.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-10-07
% Changelog:
%   2022-10-07
%     * Initial release



%% Parse arguments

% BACKWARDRNEAIMPL(OBJ, X1, XQ, F1)
narginchk(4, 4);

% BACKWARDRNEAIMPL(___)
% F0 = BACKWARDRNEAIMPL(___)
% [F0, QA] = BACKWARDRNEAIMPL(___)
nargoutchk(0, 2);



%% Algorithm

% Split state into displacement, velocity, acceleration
[q, ~, ~] = deal(xq{:});

% Local joint transformation: right -> left coordinates
T  = tform(obj, q);

% Adjoint/force transformation of joint
XJ = Ad(tform2inv(T));

% Force projected through
F0 = permute(pagemult(permute(XJ, [2, 1, 3]), permute(F1, [1, 3, 2])), [1, 3, 2]);
% Internal actuation force
Qa = transpose(obj.MotionSubspace) * F1;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
