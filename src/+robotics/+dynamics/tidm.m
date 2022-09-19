function [F0, Qa, vF0, vQa] = tidm(mdl, t, q, fext, vq, options)%#codegen
%% TIDM Tangent of inverse dynamics model of a full SMMS
%
% [QA, VQA] = TIDM(___) returns internal actuation forces QA, their variation
% VQA for a fixed-based model.
%
% [F0, QA, VF0, VQA] = TIDM(___) returns the floating-base actuation forces F0,
% their variations VF0, internal actuation forces QA, and their variation VQA.
%
% TIDM(MODEL, T, Q, FEXT, VQ)
%
% TIDM(MODEL, T, Q, FEXT, VQ, OPTIONS)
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
%   VQ                      Joint state variation structure with fields
%                             q       QxV
%                             qdot    QxV
%                             qddot   QxV
%
%   OPTIONS                 Options structure to parametrize some lower-level
%                           algorithms.
%
% Outputs:
%
%   F0                      6x1 array of forces on base. Only available if model
%                           is floating-base.
%
%   QA                      Qx1 array of internal actuation forces QAJ of every
%                           joint.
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
%       * Change `FEXT` to be a simple 6xB array instead of a struct array
%   2022-08-03
%       * Initial release



%% Parse arguments

% TIDM(MDL, T, Q, FEXT, VQ)
% TIDM(MDL, T, Q, FEXT, VQ, OPTIONS)
narginchk(5, 6);

% [QA, VQA] = IDM(MDL.FIXED)
if mdl.FixedBase
  nargoutchk(2, 2);
  
% [F0, QA, VF0, VQA] = IDM(MDL.FLOATING)
else
  nargoutchk(4, 4);
  
end

% TIDM(MDL, T, Q, FEXT, VQ)
if nargin < 6 || isempty(options)
  options = struct();
end

% Ensure state objects have the right size
 q = raw(JointState.cast(q, 'split', [ mdl.NQ , mdl.NQdot , mdl.NQddot ]));
vq = raw(JointState.cast(vq, 'split', [ mdl.NV , mdl.NV , mdl.NV ]));



%% Setup

% Number of ...
nj = mdl.NJoints;
nv = mdl.NV;

% World configuration
 kw = RigidBodyState(mdl.World.G0, twistzero(), -mdl.Gravity);
vkw = KinematicState(zeros(6, nv));

% Unit kinematic state and unit kinematic variation
 kUnit = RigidBodyState();
vkUnit = KinematicState(zeros(6, nv));

% Array of joint kinematics states KJ and of joint kinematic transformations KL
kj_ = cell(1, nj);
kl_ = cell(1, nj);
% Variations of each joint's kinematics state VKJ and of each joint's local
% kinematic transformation VKL
vkj_ = cell(1, nj);
vkl_ = cell(1, nj);

% Split big joint state vector into smaller chunks per joint
 q_ = arrayfun(@(ind) KinematicState(q(ind.Q), q(ind.Qdot), q(ind.Qddot))  , mdl.Index, 'UniformOutput', false);
vq_ = arrayfun(@(ind) KinematicState(vq(ind.VQ,:), vq(ind.VQdot,:), vq(ind.VQddot,:)), mdl.Index, 'UniformOutput', false);

% Forces on joints F and internal joint actuation Qa;
  F_ = cell(1, nj);
 vF_ = cell(1, nj);
 Qa_ = cell(1, nj);
vQa_ = cell(1, nj);



%% Forward iteration

% Forward recursion
for ij = 1:1:nj
  % Joint object
  jnt_ = mdl.Joint{ij};
  
  % Branch configuration
  brnch_ = mdl.Tree(ij);
  
  % Parent body's index
  prnt_ = brnch_.Parent;
  
  % Parent is world
  if prnt_ < 1
     kp_ =  kw;
    vkp_ = vkw;
  
  % Parent is another body
  else
     kp_ =  kj_{prnt_};
    vkp_ = vkj_{prnt_};
  
  end
  
  % Elastic joint transformation
  if isa(jnt_, 'robotics.joint.elastic.ElasticJoint')
    kl_{ij} = cosseroots.kinematics.forward( ...
        jnt_ ...
      , t ...
      , kUnit, q_{ij} ...
      , options ...
    );
    vkl_{ij} = cosseroots.variation.forward( ...
        jnt_ ...
      , t ...
      ,  kUnit,  q_{ij} ...
      , vkUnit, vq_{ij} ...
      , options ...
    );
  
  % Rigid joint transformation
  else
    kl_{ij} = robotics.joint.kinematics.forward( ...
        jnt_ ...
      , t ...
      , kp_, q_{ij} ...
      , options ...
    );
    vkl_{ij} = robotics.joint.variation.forward( ...
        jnt_ ...
      , t ...
      ,  kp_,  q_{ij} ...
      , vkp_, vq_{ij} ...
      , options ...
    );
    
  end
  
  % Child body transformation
  kj_{ij} = robotics.rnea.kinematics.forward( ...
      brnch_, kp_, kl_{ij} ...
  );
  vkj_{ij} = robotics.rnea.variation.forward( ...
      brnch_ ...
    ,  kp_,  kl_{ij} ...
    , vkp_, vkl_{ij} ...
  );
  
  % External force on body from world frame into body frame
%   Fext_ = transpose( ...
%       adg( ...
%           quat2tform( ...
%               tform2quat(state2pos(kj_{ij})) ...
%           ) ...
%       ) ...
%     ) * fext(:,ij);
   Fext_ = robotics.force.force2local(fext(:,ij), quat2tform(tform2quat(state2pos(kj_{ij}))));
  vFext_ = robotics.force.variation(Fext_, ang2twist(twist2ang(state2pos(vkj_{ij}))));
  
  % Forces on joint I from the "free-body" forces
  [Fij_, vFij_] = robotics.rnea.dynamics.tidm( ...
      mdl.Body{ij} ...
    , t ...
    , kj_{ij} ...
    , vkj_{ij} ...
  );
  
  
   F_{ij}   = Fij_ - Fext_;
  vF_{ij} = vFij_ - vFext_;

end



%% Backward Projection

% Backward recursion on body indices
for ij = nj:-1:1
  % Joint object
  jnt_ = mdl.Joint{ij};
  
  % Joint tree configuration
  brnch_ = mdl.Tree(ij);
  
  % Parent body's index
  prnt_ = brnch_.Parent;
  
  % Elastic joint transformation
  if isa(jnt_, 'robotics.joint.elastic.ElasticJoint')
    [Fj_, Qa_{ij}] = cosseroots.kinematics.backward( ...
        mdl.Joint{ij} ...
      , t ...
      , kj_{ij}, q_{ij}, -F_{ij} ...
      , options ...
    );
    [vFj_, vQa_{ij}] = cosseroots.variation.backward( ...
        mdl.Joint{ij} ...
      , t ...
      ,  kj_{ij}  ,  q_{ij},  -F_{ij} ...
      , vkj_{ij}, vq_{ij}, -vF_{ij} ...
      , options ...
    );
  
  % Rigid joint transformation
  else
    [Fj_, Qa_{ij}] = robotics.joint.kinematics.backward( ...
        mdl.Joint{ij} ...
      , t ...
      , kj_{ij}, q_{ij}, F_{ij} ...
      , options ...
    );
    [vFj_, vQa_{ij}] = robotics.joint.variation.backward( ...
        mdl.Joint{ij} ...
      , t ...
      ,  kj_{ij}  ,  q_{ij},  F_{ij} ...
      , vkj_{ij}, vq_{ij}, vF_{ij} ...
      , options ...
    );
  
  end
  
  % RNEA Backward kinematics
  % If joint is attached to a parent body, apply its forces to the associated
  % joint
  if prnt_ > 0
     F_{prnt_} = robotics.rnea.kinematics.backward( F_{prnt_},  Fj_);
    vF_{prnt_} = robotics.rnea.kinematics.backward(vF_{prnt_}, vFj_);
    
  end
  
end



%% Make Output

% [F0, QA, VF0, VQA] = BACKWARD(MDL.FLOATING)
if mdl.FloatingBase
  F0 = Qa_{1};
  Qa = cat(1, Qa_{2:end});
  vF0 = vQa_{1};
  vQa = cat(1, vQa_{2:end});
  
% [QA, VQA] = BACKWARD(MDL.FIXED)
else
  % Internal actuations stacked
  F0 = cat(1, Qa_{:});
  % Internal actuations stacked
  Qa = cat(1, vQa_{:});
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
