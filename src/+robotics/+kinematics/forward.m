function [kj, kl, kb] = forward(mdl, t, q, options)%#codegen
%% FORWARD Forward kinematics projection of a kinematic tree.
% 
% KJ = FORWARD(MDL, T, Q) returns the joints' absolute kinematics states K at
% time T given the system's joint states Q.
%
% KJ = FORWARD(___, OPTIONS) passes additional options to underlying kinematics
% algorithms.
% 
% [KJ, KL] = FOWARD(___) also returns each joint's local kinematic transformation
% in L.
%
% Inputs:
%
%   MDL                     Model object of kinematic tree.
% 
%   T                       1xN array of time values.
% 
%   Q                       Structure array of joint states with fields
%                             q       QxN
%                             qdot    QxN
%                             qddot   QxN
%
%   OPTIONS                 Options structure to parametrize lower-level
%                           kinematics algorithms.
%
% Outputs:
%
%   KJ                      Structure array of joint kinematic states with
%                           fields
%                             g       6xN
%                             eta     6xN
%                             etadot  6xN
%
%   KL                      Structure array of joints' local kinematics with
%                           fields
%                             g       6xN
%                             eta     6xN
%                             etadot  6xN



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-05
% Changelog:
%   2022-09-05
%       * Update H1 documentation to be more concise about notation
%   2022-08-23
%       * Update H1 documentation
%   2022-08-10
%       * Pass `OPTIONS` structure down to joint kinematics functions
%   2022-08-08
%       * Initial release



%% Parse arguments

% FORWARD(MDL, T, Q)
% FORWARD(MDL, T, Q, OPTIONS)
narginchk(3, 4);

% FORWARD(___)
% KJ = FORWARD(___)
% [KJ, KL] = FORWARD(___)
% [KJ, KL, KB] = FORWARD(___)
nargoutchk(0, 3);

% FORWARD(MLD, T, Q)
if nargin < 5 || isempty(options)
  options = struct();
end

% Ensure state objects have the right size
q = raw(JointState.cast(q, 'split', [ mdl.NQ , mdl.NQdot , mdl.NQddot ]));



%% Setup

% Number of ...
nj = mdl.NJoints;

% World configuration
kw = makestate('kinematics', mdl.World.G0, twistzero(), -mdl.Gravity);
k0 = makestate('kinematics');

% Array of joint kinematics states KJ and of joint kinematic transformations KL
kj_ = cell(1, nj);
kl_ = cell(1, nj);
kb_ = cell(1, nj);

% Split big joint state vector into smaller chunks per joint
q_ = arrayfun(@(ind) q([ ind.Q , ind.Qdot , ind.Qddot ]), mdl.Index, 'UniformOutput', false);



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
  
  % Child body transformation
  kj_{ij} = robotics.rnea.kinematics.forward( ...
      brnch_, kp_, kl_{ij} ...
  );
  
  kb_{ij} = robotics.rnea.kinematics.forward( ...
      brnch_, kj_{ij}, makestate('kinematics', brnch_.GBody) ...
  );

end



%% Make outputs

% KJ = FORWARD(___)
kj = cat(2, kj_{:});

% [KJ, KL] = FORWARD(___)
if nargout > 1
  kl = cat(2, kl_{:});
  
end

% [KJ, KL, KB] = FORWARD(___)
if nargout > 2
  kb = cat(2, kb_{:});
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
