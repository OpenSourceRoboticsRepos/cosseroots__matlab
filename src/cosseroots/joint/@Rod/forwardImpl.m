function [T, eta, etadot] = forwardImpl(obj, q, qdot, qddot)%#codegen
%% FORWARDIMPL
%
% Inputs:
%
%   OBJ                     Rod object.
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

% FORWARDIMPL(OBJ, Q, QDOT, QDDOT)
narginchk(4, 4);

% FORWARDIMPL(___)
% G = FORWARDIMPL(___)
% [G, ETA] = FORWARDIMPL(___)
% [G, ETA, ETADOT] = FORWARDIMPL(___)
nargoutchk(0, 3);



%% Setup of Integration

% Integration options for spectral integration
specopts = obj.SpectralIntegrationOptions;
nn = specopts.Nodes;

% Interval of integration
sspan = [ 0.0 , 1.0 ];
% Node points on forward and backward abscissae
sout = obj.SpectralNodes;

% Evaluate strains
[xi, xidot, xiddot] = strain(obj, sout, q, qdot, qddot);

% Build state of strain coordinates
d_ = cat(1, xi, xidot, xiddot);

% Result of integrations:
% Kinematics
k_ = cat(1, tparzeros(nn), twistzeros(nn), twistzeros(nn));

% Empty parameter structure
p_ = struct();



%% Forward Reconstruction

% Quaternions
Q_0 = quatzeros();

[A, b]    = odeQ(obj, sout, k_, d_, p_);
[~, Q]    = odespec({A, b}, sspan, Q_0, specopts);
k_(1:4,:) = quatnormalized(transpose(Q));


% Positions
r_0 = trveczeros();

[A, b]    = odeR(obj, sout, k_, d_, p_);
[~, r]    = odespec({A, b}, sspan, r_0, specopts);
k_(5:7,:) = transpose(r);

T = tpar2tform( ...
  tparmul( ...
      obj.JointToParentTpar ...
    , tparmul( ...
        tpar2tform(k_(1:7,end)) ...
      , obj.ChildToJointTpar ...
    ) ...
  ) ...
);

% Twists
if nargout > 1
  eta_0    = twistzeros();
  
  [A, b]     = odeEta(obj, sout, k_, d_, p_);
  [~, eta_]  = odespec({A, b}, sspan, eta_0, specopts);
  k_(8:13,:) = transpose(eta_);
  
  eta    = k_(8:13,end);
  
end


% Twist Velocities
if nargout > 2
  etadot_0 = twistzeros();
  
  [A, b]       = odeEtadot(obj, sout, k_, d_, p_);
  [~, etadot_] = odespec({A, b}, sspan, etadot_0, specopts);
  k_(14:19,:)  = transpose(etadot_);
  
  etadot = k_(14:19,end);
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
