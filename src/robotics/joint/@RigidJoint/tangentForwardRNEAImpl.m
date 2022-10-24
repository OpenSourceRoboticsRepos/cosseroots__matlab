function [vzeta, veta, vetadot] = tangentForwardRNEAImpl(obj, xq, vxq)%#codegen
%% TANGENTFORWARDRNEAIMPL Tangent of a rigid joint's forward projection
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
%   VQ                      VxMxN array of variation of generalized joint
%                           positions.
% 
%   VQDOT                   VxMxN array of variation of generalized joint
%                           velocitites.
% 
%   VQDDOT                  VxMxN array of variation of generalized joint
%                           accelerations.
%
% Outputs:
%
%   VZETA                   6xVxN array of variation of joint transmitted
%                           homogeneous transformation matrices.
% 
%   VETA                    6xVxN array of variation of joint transmitted
%                           twists.
% 
%   VETADOT                 6xVxN array of variation of joint transmitted twist
%                           velocities.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-10-07
% Changelog:
%   2022-10-07
%     * Initial release



%% Parse arguments

% TANGENTFORWARDRNEAIMPL(OBJ, XQ, VXQ)
narginchk(3, 3);

% TANGENTFORWARDRNEAIMPL(___)
% VZETA = TANGENTFORWARDRNEAIMPL(___)
% [VZETA, VETA] = TANGENTFORWARDRNEAIMPL(___)
% [VZETA, VETA, VETADOT] = TANGENTFORWARDRNEAIMPL(___)
nargoutchk(0, 3);



%% Algorithm

% Split states into displacement, velocity, acceleration
[ q,  qdot,  qddot] = deal( xq{:});
[vq, vqdot, vqddot] = deal(vxq{:});

% Get model information of joint
S    = obj.MotionSubspace;
Sdot = obj.VelocitySubspace;

% Variation of geometric transformation
vzeta   = S * vq;

% Joint twist
veta    = S * vqdot;

% Joint twist velocities
vetadot = Sdot * vqdot + ...
          + S  * vqddot;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
