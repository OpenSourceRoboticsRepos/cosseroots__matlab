function [F0, Qa] = backward(mdl, t, ~, q, fext, options)%#codegen
%% BACKWARD Backward kinematics projection of a kinematic tree
%
% QA = BACKWARD(___) returns internal actuation forces QA for a fixed-based
% model.
%
% [F0, QA] = BACKWARD(___) returns the floating-base actuation forces F0 and the
% internal actuation forces QA.
%
% [F0, QA] = BACKWARD(MDL, T, K, Q, FEXT) returns the bases actuation forces F0
% and the internal actuation forces QA time T given the bodies' kinematic states
% K and joint states Q, as well as external forces FEXT.
%
% BACKWARD(___, OPTIONS) passes additional options to underlying
% kinematics algorithms.
%
% Inputs:
%
%   MDL                     Model object of kinematic tree.
% 
%   T                       1xN array of time values.
% 
%   K                       Structure array of joint kinematics with fields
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
%   OPTIONS                 Options structure to parametrize lower-level
%                           kinematics algorithms.
%
% Outputs:
%
%   F0                      6x1 array of forces on base. Only available if model
%                           is floating-base.
%
%   QA                      Qx1 array of internal actuation forces QAJ of every
%                           joint.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-23
% Changelog:
%   2022-08-23
%       * Update H1 documentation
%   2022-08-10
%       * Pass `OPTIONS` structure down to joint kinematics functions
%   2022-08-08
%       * Initial release



%% Parse arguments

% BACKWARD(MDL, T, K, Q, FEXT)
% BACKWARD(MDL, T, K, Q, FEXT, OPTIONS)
narginchk(5, 6);

% QA = BACKWARD(MDL.FIXED)
if mdl.FixedBase
  nargoutchk(0, 1);
  
% [F0, QA] = BACKWARD(MDL.FLOATING)
else
  nargoutchk(2, 2);
  
end

% BACKWARD(MDL, T, K, Q, FEXT)
if nargin < 6 || isempty(options)
  options = struct();
end

% Ensure state objects have the right size
q = raw(JointState.cast(q, 'split', [ mdl.NQ , mdl.NQdot , mdl.NQddot ]));



%% Setup

% Number of joints/bodies
nj = mdl.NJoints;

% World configuration
kw = makestate('kinematics', mdl.World.G0, twistzero(), -mdl.Gravity);
k0 = makestate('kinematics');

% Forces on joints F and internal joint actuation Qa;
 F_ = cell(1, nj);
Qa_ = cell(1, nj);

% Split big joint state vector into smaller chunks per joint
q_ = arrayfun(@(ind) q([ ind.Q , ind.Qdot , ind.Qddot ]), mdl.Index, 'UniformOutput', false);

% Array of joint kinematics states KJ and of joint kinematic transformations KL
kj_ = cell(1, nj);
kl_ = cell(1, nj);
kb_ = cell(1, nj);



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
    kp_ = kw;
  
  % Parent is another body
  else
    kp_ = kj_{prnt_};
  
  end
  
  % Elastic joint transformation
  if isa(jnt_, 'robotics.joint.elastic.ElasticJoint')
    kl_{ij} = cosseroots.kinematics.forward( ...
        jnt_ ...
      , t ...
      , k0, q_{ij} ...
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
    
  end
  
  % State of joint transformation
  kj_{ij} = robotics.rnea.kinematics.forward( ...
      brnch_, kp_, kl_{ij} ...
  );
  
  % State of body
  kb_{ij} = robotics.rnea.kinematics.forward( ...
      brnch_, kj_{ij}, makestate('kinematics', brnch_.GBody) ...
  );

end



%% Forces on Joints

% Calculate only body forces on joints
for ij = 1:1:nj
  % External force on body from world frame into body frame
  Fext_ = transpose( ...
      adg( ...
          quat2tform( ...
              tform2quat(state2pos(kj_{ij})) ...
          ) ...
      ) ...
    ) * fext(:,ij);
  
  % Forces on joint I from the "free-body" forces
  Fij_ = robotics.rnea.dynamics.idm( ...
      mdl.Body{ij} ...
    , t ...
    , kj_{ij} ...
  );
  F_{ij} = Fij_ - Fext_;
  
end



%% Backward Projection

% Backward recursion on body indices
for ij = nj:-1:1
  % Joint object
  jnt_ = mdl.Joint{ij};
  
  % Joint tree configuration
  brnch = mdl.Tree(ij);
  
  % Parent body's index
  prnt_ = brnch.Parent;
  
  % Elastic joint transformation
  if isa(jnt_, 'robotics.joint.elastic.ElasticJoint')
    [Fj_, Qa_{ij}] = cosseroots.kinematics.backward( ...
        mdl.Joint{ij} ...
      , t ...
      , kj_{ij}, q_{ij}, -F_{ij} ...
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
  
  end
  
  % RNEA Backward kinematics
  % If joint is attached to a parent body, apply its forces to the associated
  % joint
  if prnt_ > 0
    F_{prnt_} = robotics.rnea.kinematics.backward(F_{prnt_}, Fj_);
    
  end
  
end



%% Make Outputs

% [F0, QA] = BACKWARD(MDL.FLOATING)
if mdl.FloatingBase
  F0 = Qa_{1};
  Qa = cat(1, Qa_{2:end});
  
% QA = BACKWARD(MDL.FIXED)
else
  % Internal actuations stacked
  F0 = cat(1, Qa_{:});
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
