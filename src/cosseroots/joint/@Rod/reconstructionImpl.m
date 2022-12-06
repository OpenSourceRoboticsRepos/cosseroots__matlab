function [T, eta] = reconstructionImpl(obj, s, xq)%#codegen
%% RECONSTRUCTIONIMPL
%
% Inputs:
% 
%   JOINT                   Joint object.
%
%   S                       1xN array of coordinates at which to evaluate T and
%                           ETA.
%
%   XQ                      XQ = { Q , QDOT , QDDOT }
%
% Outputs:
%
%   T                       4x4xN array of joint transmitted homogeneous
%                           transformation matrices.
% 
%   ETA                     6xN array of joint transmitted twists.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-10-07
% Changelog:
%   2022-10-07
%     * Initial release



%% Parse Arguments

% % Distal rigid body state
% T1      = x1{1};
% eta1    = x1{2};
% eta1dot = x1{3};
% Joint state
q       = xq{1};
qdot    = xq{2};
% qddot   = xq{3};

% % Distal rigid body variation
% vzeta1   = vx1{1};
% veta1    = vx1{2};
% veta1dot = vx1{3};
% % Joint state variation
% vq       = vxq{1};
% vqdot    = vxq{2};
% vqddot   = vxq{3};



%% Setup of Integration

% Integration options for spectral integration
specopts = obj.SpectralIntegrationOptions;
nn = specopts.Nodes;

% Interval of integration
sspan = [ 0.0 , 1.0 ];
% Node points on forward and backward abscissae
sout = obj.SpectralNodes;

% Evaluate strains
[xi, xidot] = strain(obj, sout, q, qdot);

% Build state of strain coordinates
d_ = cat(1, xi, xidot);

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

% Interpolate transformation parameters on requested abscissae, then turn them
% into a homogeneous transformation parameters
T = tpar2tform(Rod.deval(sspan, k_, s, 1:7));

% Twists
if nargout > 1
  eta_0    = twistzeros();
  
  [A, b]     = odeEta(obj, sout, k_, d_, p_);
  [~, eta_]  = odespec({A, b}, sspan, eta_0, specopts);
  k_(8:13,:) = transpose(eta_);
  
  % Interpolate twists on requested abscissae
  eta    = Rod.deval(sspan, k_, s, 8:13);
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
