function [vzeta, veta, vetadot] = tangentForwardImpl(obj, q, qdot, qddot, vq, vqdot, vqddot)%#codegen
%% TANGENTFORWARDIMPL Tangent of forward projection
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
%       * Initial release



%% Parse arguments

% TANGENTFORWARDIMPL(OBJ, Q, QDOT, QDDOT, VQ, VQDOT, VQDDOT)
narginchk(7, 7);

% TANGENTFORWARDIMPL(___)
% VZETA = TANGENTFORWARDIMPL(___)
% [VZETA, VETA] = TANGENTFORWARDIMPL(___)
% [VZETA, VETA, VETADOT] = TANGENTFORWARDIMPL(___)
nargoutchk(0, 3);



%% Setup of Integration

% Integration options for spectral integration
specopts = obj.SpectralIntegrationOptions;
nn = specopts.Nodes;

% Interval of integration
sspan = [ 0.0 , 1.0 ];
% Node points on forward and backward abscissae
sout = obj.SpectralNodes;

% Evaluate strains and their variation
[ xi,  xidot,  xiddot] = strain(obj, sout, q, qdot, qddot);
[vxi, vxidot, vxiddot] = tangentStrain(obj, sout, vq, vqdot, vqddot);

% Build state of deformation coordinates
% 18 x N
d_ = cat(1, xi, xidot, xiddot);

% State vector of variations of deformations
% 18 x V x N
vd_ = cat(1, vxi, vxidot, vxiddot);

% Result of integrations
% Kinematics
 k_ = cat(1, tparzeros(nn), twistzeros(nn), twistzeros(nn));
% Variation of kinematics
vk_ = zeros(18, nv, nn);



%% Reconstruction of Forward Propagation

% Quaternion
Q_0 = quatzeros();

[A, b]    = odeQ(obj, sout, k_, d_, p_);
[~, Q]    = odespec({A, b}, sspan, Q_0, specopts);
k_(1:4,:) = quatnormalized(transpose(Q));


% Positions
r_0 = trveczeros();

[A, b]    = odeR(obj, sout, k_, d_, p_);
[~, r]    = odespec({A, b}, sspan, r_0, specopts);
k_(5:7,:) = transpose(r);


% Twists
eta_0 = zeros(6, 1);

[A, b]     = odeEta(obj, sout, k_, d_, p_);
[~, eta]   = odespec({A, b}, sspan, eta_0, specopts);
k_(8:13,:) = transpose(eta);


% Twist Velocities
etadot_0 = zeros(6, 1);

[A, b]      = odeEtadot(obj, sout, k_, d_, p_);
[~, etadot] = odespec({A, b}, sspan, etadot_0, specopts);
k_(14:19,:) = transpose(etadot);



%% Forward Tangent

% Variation of Positions
vzeta_0 = twiszeros(nv);

[A, b]       = odeTangentZeta(obj, sout, k_, d_, vk_, vd_, p_);
[~, vzeta]   = odespec({A, b}, sspan, vzeta_0, specopts);
vk_(1:6,:,:) = reshape(permute(vzeta, [2, 1]), 6, [], nn);

vzeta = vk_(1:6,:,end);


% Variation of Twists
if nargout > 1
  veta_0 = twistzeros(nv);
  
  [A, b]        = odeTangentEta(obj, sout, k_, d_, vk_, vd_, p_);
  [~, veta]     = odespec({A, b}, sspan, veta_0, specopts);
  vk_(7:12,:,:) = reshape(permute(veta, [2, 1]), 6, [], nn);
  
  % Variation of distal twists
  veta = vk_(7:12,:,end);
  
end


% Variation of Twist Velocities
if nargout > 2
  vetadot_0 = twistzeros(nv);
  
  [A, b]         = odeTangentEtadot(obj, sout, k_, d_, vk_, vd_, p_);
  [~, vetadot]   = odespec({A, b}, sspan, vetadot_0, specopts);
  vk_(13:18,:,:) = reshape(permute(vetadot, [2, 1]), 6, [], nn);
  
  % Variation of distal twists velocities
  vetadot = vk_(13:18,:,end);
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
