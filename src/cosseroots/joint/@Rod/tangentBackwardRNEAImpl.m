function [vF0, vQa] = tangentBackwardRNEAImpl(obj, x1, xq, F1, vx1, vxq, vF1)%#codegen
%% TANGENTBACKWARDRNEAIMPL Tangent of backward projection
%
% Inputs:
% 
%   JOINT                   Joint object.
%
%   X1                      X1 = { T1 , ETA1 , ETA1DOT }
%
%   XQ                      XQ = {  Q , QDOT , QDDOT   }
%
%   F1                      F1
%
%   VX1                     VX1 = { VZETA1 , VETA1 , VETA1DOT }
%
%   VXQ                     VXQ = { VQ     , VQDOT , VQDDOT   }
%
%   VF1                     VF1
%
% Outputs:
%
%   VF0                     6xMxN array of variation of joint transmitted forces
%                           onto the parent body expressed in the parent's body.
% 
%   VQA                     VxMxN array of variation of generalized joint
%                           acutation forces.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-10-07
% Changelog:
%   2022-10-07
%     * Initial release



%% Parse Arguments

% Distal rigid body state
T1      = x1{1};
eta1    = x1{2};
eta1dot = x1{3};
% Joint state
q       = xq{1};
qdot    = xq{2};
qddot   = xq{3};

% Distal rigid body variation
vzeta1   = vx1{1};
veta1    = vx1{2};
veta1dot = vx1{3};
% Joint state variation
vq       = vxq{1};
vqdot    = vxq{2};
vqddot   = vxq{3};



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

% Build state structure of deformation variation
% 18 x V x N
vd_ = cat(1, vxi, vxidot, vxiddot);

% Result of integrations:
% Kinematics
k_ = cat(1, tparzeros(nn), twistzeros(nn), twistzeros(nn));
% Efforts
e_ = zeros(6 + nq, nn);
% Variation of kinematics
vk_ = zeros(18, nv, nn);
% Variation of Efforts
ve_ = zeros(6 + nq, nv, nn);



%% Reconstruction of Forward Propagation

% Quaternions
Q_0 = quatzeros();

[A, b]    = odeQ(obj, sout, k_, d_, p_);
[~, Q]    = odespec({A, b}, sspan, Q_0, specopts);
k_(1:4,:) = transpose(Q);


% Positions
r_0 = trveczeros();

[A, b]    = odeR(obj, sout, k_, d_, p_);
[~, r]    = odespec({A, b}, sspan, r_0, specopts);
k_(5:7,:) = transpose(r);


% Twists
eta_0 = twistzeros();

[A, b]     = odeEta(obj, sout, k_, d_, p_);
[~, eta]   = odespec({A, b}, sspan, eta_0, specopts);
k_(8:13,:) = transpose(eta);


% Twist Velocities
etadot_0 = twistzeros();

[A, b]      = odeEtadot(obj, sout, k_, d_, p_);
[~, etadot] = odespec({A, b}, sspan, etadot_0, specopts);
k_(14:19,:) = transpose(etadot);



%% Reconstruction of Forward Tangent

% Variation of Positions
vzeta_0 = zeros(6, nv, nn);

[A, b]       = odeTangentZeta(obj, sout, k_, d_, vk_, vd_, p_);
[~, vzeta]   = odespec({A, b}, sspan, vzeta_0, specopts);
vk_(1:6,:,:) = reshape(permute(vzeta, [2, 1]), 6, [], nn);


% Variation of Twists
veta_0 = zeros(6, nv, nn);

[A, b]        = odeTangentEta(obj, sout, k_, d_, vk_, vd_, p_);
[~, veta]     = odespec({A, b}, sspan, veta_0, specopts);
vk_(7:12,:,:) = reshape(permute(veta, [2, 1]), 6, [], nn);


% Variation of Twist Velocities
vetadot_0 = zeros(6, nv, nn);

[A, b]         = odeTangentEtadot(obj, sout, k_, d_, vk_, vd_, p_);
[~, vetadot]   = odespec({A, b}, sspan, vetadot_0, specopts);
vk_(13:18,:,:) = reshape(permute(vetadot, [2, 1]), 6, [], nn);



%% Change from Forward to Backward

% Integration interval
sspan = flip(sspan, 2);
% Integration nodes
sout = flip(sout, 2);
% Reverse the order of kinematics ...
k_ = flip(k_, 2);
% of kinematics variation ...
vk_ = flip(vk_, 3);
% of deformation ...
d_ = flip(d_, 2);
% and of deformation variation
vd_ = flip(vd_, 3);



%% Reconstruction of Backward Projection

% Internal Stresses
lambda_0 = -1 * F1(:,1);

[A, b]      = odeLambda(obj, sout, k_, d_, e_, p_);
[~, lambda] = odespec({A, b}, sspan, lambda_0, specopts);
e_(1:6,:)   = transpose(lambda);


% Generalized internal actuation
qa_0 = zeros(nq, 1);

[A, b]      = odeQa(obj, sout, k_, d_, e_, p_);
[~, qa]     = odespec({A, b}, sspan, qa_0, specopts);
e_(7:end,:) = transpose(qa);



%% Backward Tangent Propagation

% Variation of Internal Stresses
vlambda_0 = -1 * vF1;

[A, b]       = odeTangentLambda(obj, sout, k_, d_, e_, vk_, vd_, ve_, p_);
[~, vlambda] = odespec({A, b}, sspan, vlambda_0, specopts);
ve_(1:6,:,:) = reshape(permute(vlambda, [2, 1]), 6, nv, nn);

% Variation of proximal forces
vF0 = -ve_(1:6,:,end);


% Variation of Generalized Internal Actuation
if nargout > 1
  vqa_0 = zeros(nq, nv);
  
  [A, b]         = odeTangentQa(obj, sout, k_, d_, e_, vk_, vd_, ve_, p_);
  [~, vqa]       = odespec({A, b}, sspan, vqa_0, specopts);
  ve_(7:end,:,:) = reshape(permute(vqa, [2, 1]), nq, nv, nn);
  
  % Variation of proximal internal actuation
  vQa = -ve_(7:end,:,end) + ...
                          + obj.GeneralizedDampingMatrix   * vqdot + ...
                          + obj.GeneralizedStiffnessMatrix * vq ; ...
                          
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
