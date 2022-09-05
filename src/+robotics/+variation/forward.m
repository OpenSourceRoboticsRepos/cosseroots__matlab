function [vx, vj] = forward(mdl, t, q, vq, options)
%% FORWARD Variation of forward projection of a kinematic tree
%
% VX = FORWARD(MDL, T, Q, VQ)
%
% VX = FORWARD(___, OPTIONS) passes additional options to underlying kinematics
% algorithms.
%
% [VX, VJ] = FORWARD(___) also returns the variation of each joint's kinematic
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
% VX = FORWARD(___)
% [VX, VJ] = FORWARD(___)
nargoutchk(0, 2);

% FORWARD(MDL, T, Q, VQ)
if nargin < 5 || isempty(options)
  options = struct();
end



%% Setup

% Number of ...
nj = mdl.NJoints;
nv = mdl.NV;

% World object
 kw = mdl.World.X0;
vkw = mdl.World.vX0;
% Unit states
 k0 = robotics.state.kinematics();
vk0 = robotics.state.variation.kinematics(zeros(6, nv));

% Variation of each body
vx = repmat(robotics.state.variation.kinematics(), 1, nj);
vj = repmat(robotics.state.variation.kinematics(), 1, nj);



%% Algorithm

% Forward projection
[k, j] = robotics.kinematics.forward(mdl, t, q, options);

% Forward recursion
for ij = 1:1:nj
  % Joint object
  j_ = mdl.Joint(ij);
  
  % Joint tree configuration
  jt = mdl.Tree(ij);
  
  % Parent body's index
  p = jt.Parent;
  
  % Parent is another body
  if p ~= 0
     kp =  k(p);
    vkp = vx(p);
  
  % Parent is world
  else
     kp =  kw;
    vkp = vkw;
  
  end
  
  % Elastic joint transformation
  if isa(j_, 'robotics.joint.elastic.ElasticJoint')
    vj(ij) = robotics.state.variation.kinematics( ...
      cosseroots.variation.forward( ...
          mdl.Joint(ij) ...
        , t ...
        ,  k0,  q(ij) ...
        , vk0, vq(ij) ...
        , options ...
      ) ...
    );
    
  % Rigid joint transformation
  else
    vj(ij) = robotics.state.variation.kinematics( ...
      robotics.joint.variation.forward( ...
          mdl.Joint(ij) ...
        , t ...
        ,  kp,  q(ij) ...
        , vkp, vq(ij) ...
        , options ...
      ) ...
    );
    
  end
  
  % Child body transformation
  vx(ij) = robotics.state.variation.kinematics( ...
    robotics.rnea.variation.forward( ...
         kp,  j(ij) ...
      , vkp, vj(ij) ...
    ) ...
  );

end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
