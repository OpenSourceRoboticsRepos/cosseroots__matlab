function [vkj, vkl] = forward(mdl, t, q, vq, options)
%% FORWARD Variation of forward projection of a kinematic tree
%
% VKJ = FORWARD(MDL, T, Q, VQ)
%
% VKJ = FORWARD(___, OPTIONS) passes additional options to underlying kinematics
% algorithms.
%
% [VKJ, VKL] = FORWARD(___) also returns the variation of each joint's kinematic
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
%   VX                      Structure array of kinematic variations of bodies
%                           with fields
%                             zeta    6xVxN
%                             eta     6xVxN
%                             etadot  6xVxN
%
%   VJ                      Structure array of kinematics variations of joints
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



% %% Setup
% 
% % Number of ...
% nj = mdl.NJoints;
% nv = mdl.NV;
% 
% % World object
%  kw = mdl.World.X0;
% vkw = mdl.World.vX0;
% % Unit states
%  k0 = robotics.state.kinematics();
% vk0 = robotics.state.variation.kinematics(zeros(6, nv));
% 
% % Variation of each body
% vkj = repmat(robotics.state.variation.kinematics(), 1, nj);
% vkl = repmat(robotics.state.variation.kinematics(), 1, nj);



% %% Algorithm
% 
% % Forward projection
% [k, j] = robotics.kinematics.forward(mdl, t, q, options);
% 
% % Forward recursion
% for ij = 1:1:nj
%   % Joint object
%   j_ = mdl.Joint(ij);
%   
%   % Joint tree configuration
%   jt = mdl.Tree(ij);
%   
%   % Parent body's index
%   p = jt.Parent;
%   
%   % Parent is another body
%   if p ~= 0
%      kp =  k(p);
%     vkp = vkj(p);
%   
%   % Parent is world
%   else
%      kp =  kw;
%     vkp = vkw;
%   
%   end
%   
%   % Elastic joint transformation
%   if isa(j_, 'robotics.joint.elastic.ElasticJoint')
%     vkl(ij) = robotics.state.variation.kinematics( ...
%       cosseroots.variation.forward( ...
%           mdl.Joint(ij) ...
%         , t ...
%         ,  k0,  q(ij) ...
%         , vk0, vq(ij) ...
%         , options ...
%       ) ...
%     );
%     
%   % Rigid joint transformation
%   else
%     vkl(ij) = robotics.state.variation.kinematics( ...
%       robotics.joint.variation.forward( ...
%           mdl.Joint(ij) ...
%         , t ...
%         ,  kp,  q(ij) ...
%         , vkp, vq(ij) ...
%         , options ...
%       ) ...
%     );
%     
%   end
%   
%   % Child body transformation
%   vkj(ij) = robotics.state.variation.kinematics( ...
%     robotics.rnea.variation.forward( ...
%          kp,  j(ij) ...
%       , vkp, vkl(ij) ...
%     ) ...
%   );
% 
% end



%% Setup

% Number of ...
nt = numel(t);
nj = mdl.NJoints;
nv = mdl.NV;

% World configuration
 kw = mdl.World.X0;
 k0 = robotics.state.kinematics(tformunit(nt));
vkw = mdl.World.vX0;
vk0 = robotics.state.variation.kinematics(zeros(6, nv));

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
        , k0, q_ ...
        , options ...
      ) ...
    );
    vkl(:,:,ij) = cosseroots.variation.forward( ...
        j_ ...
      , t ...
      ,  k0,  q_ ...
      , vk0, vq_ ...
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
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
