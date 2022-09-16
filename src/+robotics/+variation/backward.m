function [vF0, vQa] = backward(mdl, t, k, q, fext, vk, vq, options)%#codegen
%% BACKWARD Variation of backward projection of a kinematic tree
%
% QA = BACKWARD(___) returns internal actuation forces variation VQA for a
% fixed-based model.
%
% [F0, QA] = BACKWARD(___) returns the floating-base actuation force variations
% VF0 and the internal actuation force variation VQA.
%
% VF0QA = BACKWARD(MDL, T, K, Q, FEXT, VK, VQ) calculates the variation of the
% root forces F0 and internal actuation QA for a given model, its current
% kinematic and joint states K and Q, respectively, under the variations of
% kinematics VK and variation of joints VQ.
%
% VF0QA = BACKWARD(___, OPTIONS) passes additional options to underlying
% kinematics algorithms.
%
% Inputs:
%
%   MDL                     Model object of kinematic tree.
% 
%   T                       1xN array of time values.
% 
%   K                       Structure array of body kinematics with fields
%                             g       7xN
%                             eta     6xN
%                             etadot  6xN
% 
%   Q                       Structure array of joint states with fields
%                             q       QxN
%                             qdot    QxN
%                             qddot   QxN
% 
%   FEXT                    6xB array of external forces on each body.
%
%   VK                      Structure array of kinematic variations with fields
%                             zeta    6xVxN
%                             eta     6xVxN
%                             etadot  6xVxN
%
%   VQ                      Structure array of joint variations with fields
%                             q       QxVxN
%                             qdot    QxVxN
%                             qddot   QxVxN
%
%   OPTIONS                 Options structure to parametrize lower-level
%                           kinematics algorithms.
%
% Outputs:
%
%   VF0                     6xV array of floating-base force variations. Only
%                           available if model is floating-base.
%
%   VQA                     QxV array of internal actuation force variations
%                           VQAJ of every joint.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-10
% Changelog:
%   2022-08-10
%       * Pass `OPTIONS` structure down to joint kinematics functions
%   2022-08-08
%       * Initial release



%% Parse arguments

% BACKWARD(SYS, T, K, Q, FEXT, VK, VQ)
% BACKWARD(SYS, T, K, Q, FEXT, VK, VQ, OPTIONS)
narginchk(7, 8);

% VQA = BACKWARD(MDL.FIXED)
if mdl.FixedBase
  nargoutchk(0, 1);
  
% [VF0, VQA] = BACKWARD(MDL.FLOATING)
else
  nargoutchk(2, 2);
  
end

% BACKWARD(___)
% VF0QA = BACKWARD(___)
if nargin < 8 || isempty(options)
  options = struct();
end

% Ensure state objects have the right size
 q = raw(JointState.cast(q, 'split', [ mdl.NQ , mdl.NQdot , mdl.NQddot ]));
vq = raw(JointState.cast(vq, 'split', [ mdl.NV , mdl.NV , mdl.NV ]);



%% Setup

% Number of joints/bodies
nj = mdl.NJoints;
nv = mdl.NV;

% Forces on joints
F_ = cell(1, nj);

% Split big joint state vector into smaller chunks per joint
 q_ = arrayfun(@(ind) q([ ind.Q , ind.Qdot , ind.Qddot ]), mdl.Index, 'UniformOutput', false);
vq_ = arrayfun(@(ind) vq([ ind.VQ , ind.VQdot , ind.VQddot ],:), mdl.Index, 'UniformOutput', false);

% Variation of joint transmitted and internal forces
 vF_ = cell(1, nj);
vQa_ = cell(1, nj);

k_ = cell(1, nj);
vk_ = cell(1, nj);
for ij = 1:nj
   k_{ij} =  k(:,ij);
  vk_{ij} = vk(:,:,ij);
end



%% Forces on Joints

% Calculate only body forces on joints
for ij = 1:1:nj
  % External force on body in body frame
  Fext_ = transpose( ...
      adg( ...
          quat2tform( ...
              tform2quat(state2pos(k_{ij})) ...
          ) ...
      ) ...
    ) * fext(:,ij);
  vFext_ = robotics.force.variation(ang2twist(twist2ang(vk2zeta(vk_{ij}))), Fext_);
  
  % Force on joint
  [Fij_, vFij_] = robotics.rnea.dynamics.tidm( ...
      mdl.Body{ij} ...
    , t ...
    ,  k_{ij} ...
    , vk_{ij} ...
  );
  
   F_{ij} =  Fij_ -  Fext_;
  vF_{ij} = vFij_ - vFext_;
  
end



%% Algorithm

% Backward variation
for ij = nj:-1:1
  % Joint object
  jnt_ = mdl.Joint{ij};
  
  % Joint tree configuration
  brnch_ = mdl.Tree(ij);
  
  % Parent body's index
  prnt_ = brnch_.Parent;
  
  % Elastic joint transformation
  if isa(jnt_, 'robotics.joint.elastic.ElasticJoint')
    [vFj_, vQa_{ij}] = cosseroots.variation.backward( ...
        mdl.Joint{ij} ...
      , t ...
      ,  k_{ij}  ,  q_{ij},  -F_{ij} ...
      , vk_{ij}, vq_{ij}, -vF_{ij} ...
      , options ...
    );
  
  % Rigid joint transformation
  else
    [vFj_, vQa_{ij}] = robotics.joint.variation.backward( ...
        mdl.Joint{ij} ...
      , t ...
      ,  k_{ij}  ,  q_{ij},  F_{ij} ...
      , vk_{ij}, vq_{ij}, vF_{ij} ...
      , options ...
    );
  
  end
  
  % RNEA Backward kinematics
  % If joint is attached to a parent body, apply its forces to the associated
  % joint
  if prnt_ > 0
    vF_{prnt_} = robotics.rnea.kinematics.backward(vF_{prnt_}, vFj_);
    
  end
  
end



%% Make Output

% [VF0, VQA] = BACKWARD(MDL.FLOATING)
if mdl.FloatingBase
  vF0 = vQa_{1};
  vQa = cat(1, vQa_{2:end});
  
% VQA = BACKWARD(MDL.FIXED)
else
  % Internal actuations stacked
  vF0 = cat(1, vQa_{:});
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
