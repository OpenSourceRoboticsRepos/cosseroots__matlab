function [vkj, vkl] = forward(mdl, t, q, vq, options)%#codegen
%% FORWARD Variation of forward projection of a kinematic tree
%
% VJ = FORWARD(MDL, T, Q, VQ)
%
% VJ = FORWARD(___, OPTIONS) passes additional options to underlying kinematics
% algorithms.
%
% [VJ, VL] = FORWARD(___) also returns the variation of each joint's kinematic
% transformation.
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
%   VKJ                     Structure array of kinematic variations of bodies
%                           with fields
%                             zeta    6xVxN
%                             eta     6xVxN
%                             etadot  6xVxN
%
%   VKL                     Structure array of kinematics variations of joints
%                           with fields
%                             zeta    6xVxN
%                             eta     6xVxN
%                             etadot  6xVxN



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-10
% Changelog:
%   2022-08-10
%       * Pass `OPTIONS` structure down to joint kinematics functions
%   2022-08-08
%       * Initial release



%% Parse arguments

% FORWARD(MDL, T, Q, VQ)
% FORWARD(MDL, T, Q, VQ, OPTIONS)
narginchk(4, 5);

% FORWARD(___)
% VKJ = FORWARD(___)
% [VKJ, VKL] = FORWARD(___)
nargoutchk(0, 2);

% FORWARD(MDL, T, Q, VQ)
if nargin < 5 || isempty(options)
  options = struct();
end

% Ensure state objects have the right size
q = raw(JointState.cast(q, 'split', [ mdl.NQ , mdl.NQdot , mdl.NQddot ]));



%% Setup

% Number of ...
nj = mdl.NJoints;
nv = mdl.NV;

% World configuration
 kw = mdl.World.X0;
vkw = mdl.World.vX0;

 kUnit = makestate('kinematics');
vkUnit = repmat(makestate('KinematicsVariation'), [ 1 , nv ]);

% Array of joint kinematics states KJ and of joint kinematic transformations KL
kj_ = cell(1, nj);
kl_ = cell(1, nj);
% Variations of each joint's kinematics state VKJ and of each joint's local
% kinematic transformation VKL
vkj_ = cell(1, nj);
vkl_ = cell(1, nj);

% Split big joint state vector into smaller chunks per joint
 q_ = arrayfun(@(ind)  q([ ind.Q  , ind.Qdot  , ind.Qddot ])   , mdl.Index, 'UniformOutput', false);
vq_ = arrayfun(@(ind) vq([ ind.VQ , ind.VQdot , ind.VQddot ],:), mdl.Index, 'UniformOutput', false);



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
     kl_{ij}   = cosseroots.kinematics.forward( ...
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
     kl_{ij}   = robotics.joint.kinematics.forward( ...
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

  % Variation of joint kinematic state
  vkj_{ij} = robotics.rnea.variation.forward( ...
      brnch_ ...
    ,  kp_,  kl_{ij} ...
    , vkp_, vkl_{ij} ...
  );
  
end



%% Make Outputs

% VKJ = FORWARD(___)
vkj = cat(3, vkj_{:});

% [VKJ, VKL] = FORWARD(___)
if nargout > 1
  vkl = cat(3, vkl_{:});
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
