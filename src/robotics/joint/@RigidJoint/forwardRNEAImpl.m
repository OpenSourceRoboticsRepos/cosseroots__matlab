function [T, eta, etadot] = forwardRNEAImpl(obj, xq)%#codegen
%% FORWARDRNEAIMPL Forward projection of a rigid joint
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
% Outputs:
%
%   T                       4x4xN array of joint transmitted homogeneous
%                           transformation matrices.
% 
%   ETA                     6xN array of joint transmitted twists.
% 
%   ETADOT                  6xN array of joint transmitted twist velocities.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-10-07
% Changelog:
%   2022-10-07
%     * Initial release



%% Parse arguments

% FORWARDRNEAIMPL(OBJ, XQ)
narginchk(2, 2);

% FORWARDRNEAIMPL(___)
% T = FORWARDRNEAIMPL(___)
% [T, ETA] = FORWARDRNEAIMPL(___)
% [T, ETA, ETADOT] = FORWARDRNEAIMPL(___)
nargoutchk(0, 3);



%% Algorithm

% Split state into displacement, velocity, acceleration
[q, qdot, qddot] = deal(xq{:});

% Get subspace matrices
S    = obj.MotionSubspace;
Sdot = obj.VelocitySubspace;

% Local transformation of joint from right side to left side
T      = tform(obj, q);

% Joint twist
eta    = S * qdot;

% Joint twist velocities
etadot = Sdot * qdot + ...
        + S   * qddot;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
