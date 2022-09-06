function [F0Qa, F] = backward(mdl, t, k, q, fext, options)
%% BACKWARD Backward kinematics projection of a kinematic tree
% 
% F0QA = BACKWARD(MDL, T, K, Q, FEXT) returns the systems actuation forces and
% moments F0QA = [ F0 ; QA ] at time T given the bodies' kinematic states K and
% joint states Q, as well as external forces FEXT.
%
% F0QA = BACKWARD(___, OPTIONS) passes additional options to underlying
% kinematics algorithms.
%
% [F0QA, F] = BACKWARD(___) also returns the forces and efforts F inside each
% joint.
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
%   F0QA                    Qx1 array of internal joint forces QA of every joint
%                           if MDL is fixed-based, otherwise a (6+Q)x1 array of
%                           internal joint forces QA and of root forces F0.
%
%   F                       Structure array of effort states of each joint.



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

% BACKWARD(___)
% F0QA = BACKWARD(___)
% [F0QA, F] = BACKWARD(___)
nargoutchk(0, 2);

% BACKWARD(MDL, T, K, Q, FEXT)
if nargin < 6 || isempty(options)
  options = struct();
end



%% Setup

% Number of joints/bodies
nj = mdl.NJoints;

% World configuration
F0 = zeros(6, 1);

% Forces on joints F and internal joint actuation Qa;
F  = zeros(6, nj);
Qa = cell(1, nj);

% Efforts from joints onto their parents and internal efforts
Fjp = zeros(6, nj);

% Split big joint state vector into smaller chunks per joint
qj = arrayfun(@(ind) q([ ind.Q , ind.Qdot , ind.Qddot ]), mdl.Index, 'UniformOutput', false);



%% Forces on Joints

% Calculate only body forces on joints
for ij = 1:1:nj
  % External force on body from world frame into body frame
  Fext_ = transpose( ...
      adg( ...
          quat2tform( ...
              tform2quat(k2tform(k(:,ij))) ...
          ) ...
      ) ...
    ) * fext(:,ij);
  % Forces on joint I from the "free-body" forces
  Fij_ = robotics.rnea.dynamics.idm( ...
      mdl.Body{ij} ...
    , t ...
    , k(:,ij) ...
  );
  F(:,ij) = Fij_ - Fext_;
  
end



%% Backward Projection

% Backward recursion on body indices
for ij = nj:-1:1
  % Joint tree configuration
  b_ = mdl.Tree(ij);
  % Joint object
  j_ = mdl.Joint{ij};
  
  % State of joint
  q_ = qj{ij};
  
  % Parent body's index
  p_ = b_.Parent;
  
  % Elastic joint transformation
  if isa(j_, 'robotics.joint.elastic.ElasticJoint')
    Fb_ = cosseroots.kinematics.backward( ...
        mdl.Joint{ij} ...
      , t ...
      , k(:,ij), q_, -F(:,ij) ...
      , options ...
    );
  
  % Rigid joint transformation
  else
    Fb_ = robotics.joint.kinematics.backward( ...
        mdl.Joint{ij} ...
      , t ...
      , k(:,ij), q_, F(:,ij) ...
      , options ...
    );
  
  end
  
  % Split return value of backward kinematics into forces and actuation
  F_     = Fb_([1,2,3,4,5,6]);
  Qa{ij} = Fb_(7:end);
  
  % RNEA Backward kinematics
  % If body's parent is world, apply force to world
  if p_ < 1
    F0 = F0 + F_;
    
  % Else if body has a parent, apply the joint's transmitted force to it
  else
    F(:,p_) = robotics.rnea.kinematics.backward(F(:,p_), F_);
    
  end
  
end



%% Make Output

% Stack all internal joint actuations
F0Qa = cat(1, Qa{:});
% If the system is fixed base
if ~mdl.FloatingBase
  % Also append the base actuation
  F0Qa = cat(1, F0, F0Qa);
end

%{
% If the model is not a floating base, its first joint is a fixed joint so we
% pop it off the internal joint actuation
if ~mdl.FloatingBase
  Qa{1} = [];
end
F0Qa = cat(1, Qa{:});
%}


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
