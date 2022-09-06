function vF0Qa = backward(mdl, t, k, q, fext, vk, vq, options)
%% BACKWARD Variation of backward projection of a kinematic tree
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
%   VF0QA                   Description of argument VF0QA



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

% BACKWARD(___)
% VF0QA = BACKWARD(___)
nargoutchk(0, 1);

% BACKWARD(___)
% VF0QA = BACKWARD(___)
if nargin < 8 || isempty(options)
  options = struct();
end



%% Setup

% Number of joints/bodies
nj = mdl.NJoints;
nv = mdl.NV;

% World configuration
vF0 = zeros(6, nv);

% Forces on joints
F = repmat(robotics.state.effort(), 1, nj);
F = zeros(6, nj);
Qa = cell(1, nj);

% Split big joint state vector into smaller chunks per joint
 qj = arrayfun(@(ind) q([ ind.Q , ind.Qdot , ind.Qddot ]), mdl.Index, 'UniformOutput', false);
vqj = arrayfun(@(ind) vq([ ind.VQ , ind.VQdot , ind.VQddot ],:), mdl.Index, 'UniformOutput', false);

% Variation of joint transmitted and, K, Q, FEXT, VK, VQ internal forces
vF   = repmat(robotics.state.variation.effort(), 1, nj);
vFjp = repmat(robotics.state.variation.effort(), 1, nj);
 vF = zeros(6, nv, nj);
vQa = cell(1, nj);



%% Forces on Joints

% Calculate only body forces on joints
for ij = 1:1:nj
  % External force on body in body frame
  Fext_ = transpose( ...
      adg( ...
          quat2tform( ...
              tform2quat(k2tform(k(:,ij))) ...
          ) ...
      ) ...
    ) * fext(:,ij);
  vFext_ = robotics.force.variation(ang2twist(twist2ang(vk2zeta(vk(:,:,ij)))), Fext_);
  
  % Force on joint
  [Fij_, vFij_] = robotics.rnea.dynamics.tidm( ...
      mdl.Body{ij} ...
    , t ...
    , k(:,ij) ...
    , vk(:,:,ij) ...
  );
  
   F(:,ij)   =  Fij_ -  Fext_;
  vF(:,:,ij) = vFij_ - vFext_;
  
end



%% Algorithm

% Backward variation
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
    vFb_ = cosseroots.variation.backward( ...
        mdl.Joint{ij} ...
      , t ...
      ,  k(:,ij)  ,  q_,  -F(:,ij) ...
      , vk(:,:,ij), vq_, -vF(:,:,ij) ...
      , options ...
    );
  
  % Rigid joint transformation
  else
    vFb_ = robotics.joint.variation.backward( ...
        mdl.Joint{ij} ...
      , t ...
      ,  k(:,ij)  ,  q_,  F(:,ij) ...
      , vk(:,:,ij), vq_, vF(:,:,ij) ...
      , options ...
    );
  
  end
  
  % Split return value of backward kinematics into forces and actuation
  vF_     = vFb_([1,2,3,4,5,6],:,:);
  vQa{ij} = vFb_(7:end,:,:);
  
  % RNEA Backward kinematics
  % If body's parent is world, apply force to world
  if p_ < 1
    vF0 = vF0 + vF_;
  
  % Else if body has a parent, apply the joint's transmitted force to it
  else
    vF(:,:,p_) = robotics.rnea.kinematics.backward(vF(:,:,p_), vF_);
    
  end
  
end



%% Make Output


% Stack all internal joint actuations
vF0Qa = cat(1, vQa{:});
% If the system is fixed base
if ~mdl.FloatingBase
  % Also append the base actuation
  vF0Qa = cat(1, vF0, vF0Qa);
  
end

% % Floating base: stack all internal joint actuations
% if mdl.FloatingBase
%   vF0Qa = cat(1, vFjp.qa);
% 
% % Fixed base: stack base forces and joint actuation forces
% else
%   vF0Qa = cat(1, vF0, vFjp.qa);
%   
% end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
