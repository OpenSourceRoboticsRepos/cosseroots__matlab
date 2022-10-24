function [F0, Qa] = backwardImpl(obj, T1, eta1, eta1dot, q, qdot, qddot, F1)%#codegen
%% BACKWARDIMPL
%
% Inputs:
%
%   OBJ                     Rod object.
%
%   T1                      4x4 homogeneous transformation matrices of global
%                           distal displacement.
%
%   ETA1                    6x1 array of distal twists viewed in local joint
%                           coordinates.
%
%   ETA1DOT                 6x1 array of global distal twist velocities viewed
%                           in local joint coordinates.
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

% BACKWARDIMPL(OBJ, T1, ETA1, ETA1DOT, Q, QDOT, QDDOT, F1)
narginchk(8, 8);

% BACKWARDIMPL(___)
% F0 = BACKWARDIMPL(___)
% [F0, QA] = BACKWARDIMPL(___)
nargoutchk(0, 2);



%% Setup of Integration

% Integration options for spectral integration
specopts = obj.SpectralIntegrationOptions;
nn = specopts.Nodes;
nq = obj.PositionNumber;

% Interval of integration
sspan = [ 1.0 , 0.0 ];
% Node points on forward abscissae
sout = flip(obj.SpectralNodes);

% Evaluate strains
[xi, xidot, xiddot] = strain(obj, sout, q, qdot, qddot);

% Build state of deformation coordinates
d_ = cat(1, xi, xidot, xiddot);

% Result of integrations:
% Kinematics
k_ = cat(1, tparzeros(nn), twistzeros(nn), twistzeros(nn));
% Efforts
e_ = zeros(6 + nq, nn);

% Empty parameter structure
p_ = struct();

% Convert distal homogeneous transformation matrix to its homogeneous parameters
g = tform2tpar(T1);



%% Kinematic Reconstruction on Backward

% Quaternions
Q_0 = tpar2quat(g);

[A, b]    = odeQ(obj, sout, k_, d_, p_);
[~, Q]    = odespec({A, b}, sspan, Q_0, specopts);
k_(1:4,:) = quatnormalized(transpose(Q));


% Positions
r_0 = tpar2trvec(g);

[A, b]    = odeR(obj, sout, k_, d_, p_);
[~, r]    = odespec({A, b}, sspan, r_0, specopts);
k_(5:7,:) = transpose(r);


% Twists
eta_0    = eta1;

[A, b]     = odeEta(obj, sout, k_, d_, p_);
[~, eta1]   = odespec({A, b}, sspan, eta_0, specopts);
k_(8:13,:) = transpose(eta1);


% Twist Velocities
etadot_0 = eta1dot();

[A, b]      = odeEtadot(obj, sout, k_, d_, p_);
[~, eta1dot] = odespec({A, b}, sspan, etadot_0, specopts);
k_(14:19,:) = transpose(eta1dot);



%% Backward Propagation

% Internal stresses
F0_0 = -F1(:,1);

[A, b]      = odeLambda(obj, sout, k_, d_, e_, p_);
[~, lambda] = odespec({A, b}, sspan, F0_0, specopts);
e_(1:6,:)   = transpose(lambda);

% Proximal forces
F0 = -e_(1:6,end);


% Generalized Internal Actuation
if nargout > 1
  Qa_0 = zeros(nq, 1);
  
  [A, b]      = odeQa(obj, sout, k_, d_, e_, p_);
  [~, Qa_]    = odespec({A, b}, sspan, Qa_0, specopts);
  e_(7:end,:) = transpose(Qa_);
  
  % Internal actuation forces
  Qa = -e_(7:end,end) + ...
                      + obj.GeneralizedDampingMatrix   * qdot + ...
                      + obj.GeneralizedStiffnessMatrix * q ; ...
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
