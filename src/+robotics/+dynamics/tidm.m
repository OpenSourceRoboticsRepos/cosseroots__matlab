function [F0Qa, vF0Qa] = tidm(mdl, t, q, fext, vq, options)
%% TIDM Tangent of inverse dynamics model of a full SMMS
%
% [F0QA, VF0QA] = TIDM(MDL, T, Q, FEXT, VQ)
%
% [F0QA, VF0QA] = TIDM(MDL, T, Q, FEXT, VQ, OPTIONS)
%
% Inputs:
%
%   MDL                     Model object.
% 
%   T                       Scalar time at which to evaluate the IDM.
%
%   Q                       Joint state structure with fields
%                             q       Qx1
%                             qdot    Qx1
%                             qddot   Qx1
% 
%   FEXT                    6xB array of external forces acting on the system's
%                           B bodies in world coordinates.
%
%   Q                       Joint state structure with fields
%                             q       QxV
%                             qdot    QxV
%                             qddot   QxV
%
%   OPTIONS                 Options structure to parametrize some lower-level
%                           algorithms.
%
% Outputs:
%
%   F0QA                    (6+Q)x1 vector F0QA = [ F0 ; QA ] of forces F0
%                           acting on the floating base and QA of net internal
%                           actuation forces on each joint.
%
%   VF0QA                   (6+Q)xV array VF0QA = [ VF0 ; VQA ] of variation of
%                           floating-base forces VF0 and of variation of joint
%                           actuation forces VQA.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-10
% Changelog:
%   2022-08-10
%       * Pass `OPTIONS` structure down to joint kinematics functions
%       * Change `FEXT` to be a simple 6xB array instead of a struct array
%   2022-08-03
%       * Initial release



%% Parse arguments

% TIDM(MDL, T, Q, FEXT, VQ)
% TIDM(MDL, T, Q, FEXT, VQ, OPTIONS)
narginchk(5, 6);

% [F0QA, VF0QA] = TIDM(___)
nargoutchk(2, 2);

% TIDM(MDL, T, Q, FEXT, VQ)
if nargin < 6 || isempty(options)
  options = struct();
end



%% Setup

% Number of ...
nj = mdl.NJoints;
nv = mdl.NV;

% World configuration
 kw = mdl.World.X0;
vkw = mdl.World.vX0;

% Forces onto world at base
 F0 = zeros(6, 1);
vF0 = zeros(6, nv);

% Unit kinematic state and unit kinematic variation
 kUnit = robotics.state.kinematics(tformunit());
vkUnit = robotics.state.variation.kinematics(zeros(6, nv));

% Array of joint kinematics states KJ and of joint kinematic transformations KL
kj = zeros(7 + 6 + 6, nj);
kl = zeros(7 + 6 + 6, nj);
% Variations of each joint's kinematics state VKJ and of each joint's local
% kinematic transformation VKL
vkj = zeros(6 + 6 + 6, nv, nj);
vkl = zeros(6 + 6 + 6, nv, nj);

% Split big joint state vector into smaller chunks per joint
 qj = arrayfun(@(ind) q([ ind.Q , ind.Qdot , ind.Qddot ]), mdl.Index, 'UniformOutput', false);
vqj = arrayfun(@(ind) vq([ ind.VQ , ind.VQdot , ind.VQddot ],:), mdl.Index, 'UniformOutput', false);

% Forces on joints F and internal joint actuation Qa;
 F  = zeros(6, nj);
 vF = zeros(6, nv, nj);
 Qa = cell(1, nj);
vQa = cell(1, nj);



%% Forward iteration

% Forward recursion
for ij = 1:1:nj
  % Joint object
  j_ = mdl.Joint{ij};
  
  % State vector of joint
  q_  = qj{ij};
  vq_ = vqj{ij};
  
  % Branch configuration
  b_ = mdl.Tree(ij);
  
  % Parent body's index
  p_ = b_.Parent;
  
  % Parent is world
  if p_ < 1
     kp_ =  kw;
    vkp_ = vkw;
  
  % Parent is another body
  else
     kp_ =  kj(:,p_);
    vkp_ = vkj(:,:,p_);
  
  end
  
  % Elastic joint transformation
  if isa(j_, 'robotics.joint.elastic.ElasticJoint')
    kl(:,ij) = robotics.state.kinematics( ...
      cosseroots.kinematics.forward( ...
          j_ ...
        , t ...
        , kUnit, q_ ...
        , options ...
      ) ...
    );
    vkl(:,:,ij) = cosseroots.variation.forward( ...
        j_ ...
      , t ...
      ,  kUnit,  q_ ...
      , vkUnit, vq_ ...
      , options ...
    );
  
  % Rigid joint transformation
  else
    kl(:,ij) = robotics.state.kinematics( ...
      robotics.joint.kinematics.forward( ...
          j_ ...
        , t ...
        , kp_, q_ ...
        , options ...
      ) ...
    );
    vkl(:,:,ij) = robotics.joint.variation.forward( ...
        j_ ...
      , t ...
      ,  kp_,  q_ ...
      , vkp_, vq_ ...
      , options ...
    );
    
  end
  
  % Child body transformation
  kj(:,ij) = robotics.state.kinematics( ...
    robotics.rnea.kinematics.forward( ...
        b_, kp_, kl(:,ij) ...
    ) ...
  );
  vkj(:,:,ij) = robotics.rnea.variation.forward( ...
      b_ ...
    ,  kp_,  kl(:,ij) ...
    , vkp_, vkl(:,ij) ...
  );
  
  % External force on body from world frame into body frame
  Fext_ = transpose( ...
      adg( ...
          quat2tform( ...
              tform2quat(k2tform(kj(:,ij))) ...
          ) ...
      ) ...
    ) * fext(:,ij);
  % Forces on joint I from the "free-body" forces
  Fij_ = robotics.rnea.dynamics.idm( ...
      mdl.Body{ij} ...
    , t ...
    , kj(:,ij) ...
  );
  F(:,ij) = Fij_ - Fext_;

end



%% Forces on Joints

% Calculate only body forces on joints
for ij = 1:1:nj
  
end



%% Backward Projection

% Backward recursion on body indices
for ij = nj:-1:1
  % Joint tree configuration
  b_ = mdl.Tree(ij);
  % Joint object
  j_ = mdl.Joint{ij};
  
  % State of joint
   q_ =  qj{ij};
  vq_ = vqj{ij};
  
  % Parent body's index
  p_ = b_.Parent;
  
  % Elastic joint transformation
  if isa(j_, 'robotics.joint.elastic.ElasticJoint')
    Fb_ = cosseroots.kinematics.backward( ...
        mdl.Joint{ij} ...
      , t ...
      , kj(:,ij), q_, -F(:,ij) ...
      , options ...
    );
    vFb_ = cosseroots.variation.backward( ...
        mdl.Joint{ij} ...
      , t ...
      ,  kj(:,ij)  ,  q_,  -F(:,ij) ...
      , vkj(:,:,ij), vq_, -vF(:,:,ij) ...
      , options ...
    );
  
  % Rigid joint transformation
  else
    Fb_ = robotics.joint.kinematics.backward( ...
        mdl.Joint{ij} ...
      , t ...
      , kj(:,ij), q_, F(:,ij) ...
      , options ...
    );
    vFb_ = robotics.joint.variation.backward( ...
        mdl.Joint{ij} ...
      , t ...
      ,  kj(:,ij)  ,  q_,  F(:,ij) ...
      , vkj(:,:,ij), vq_, vF(:,:,ij) ...
      , options ...
    );
  
  end
  
  % Split return value of backward kinematics into forces and actuation
  F_     = Fb_([1,2,3,4,5,6]);
  Qa{ij} = Fb_(7:end);
  vF_    = vFb_([1,2,3,4,5,6],:,:);
  vQa{ij} = vFb_(7:end,:,:);
  
  % RNEA Backward kinematics
  % If body's parent is world, apply force to world
  if p_ < 1
    F0 = F0 + F_;
    vF0 = vF0 + vF_;
    
  % Else if body has a parent, apply the joint's transmitted force to it
  else
     F(:,p_)   = robotics.rnea.kinematics.backward(F(:,p_), F_);
    vF(:,:,p_) = robotics.rnea.kinematics.backward(vF(:,:,p_), vF_);
    
  end
  
end



%% Make Output

% Stack all internal joint actuations
F0Qa = cat(1, Qa{:});
% Stack all internal joint actuations
vF0Qa = cat(1, vQa{:});

% If the system is fixed base
if ~mdl.FloatingBase
  % Also append the base actuation
  F0Qa = cat(1, F0, F0Qa);
  
  % Also append the base actuation
  vF0Qa = cat(1, vF0, vF0Qa);
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
