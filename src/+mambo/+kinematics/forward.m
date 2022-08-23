function [x, j] = forward(mdl, t, q, options)
%% FORWARD Forward kinematics projection of a kinematic tree.
% 
% X = FORWARD(MDL, T, Q) returns the bodies' absolute kinematics states X at
% time T given the joint states Q.
%
% X = FORWARD(___, OPTIONS) passes additional options to underlying kinematics
% algorithms.
% 
% [X, J] = FOWARD(___) also returns each joint's kinematic transformation state
% in J.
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
%   X                       Structure array of body kinematics with fields
%                             g       6xN
%                             eta     6xN
%                             etadot  6xN
%
%   J                       Structure array of joint kinematics with fields
%                             g       6xN
%                             eta     6xN
%                             etadot  6xN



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

% FORWARD(MDL, T, Q)
% FORWARD(MDL, T, Q, OPTIONS)
narginchk(3, 4);

% FORWARD(___)
% X = FORWARD(___)
% [X, J] = FORWARD(___)
nargoutchk(0, 2);

% FORWARD(MLD, T, Q)
if nargin < 5 || isempty(options)
  options = struct();
end



%% Setup

% Number of ...
nt = numel(t);
nj = mdl.NJoints;

% World configuration
xw = mdl.World.X0;
x0 = robotics.state.kinematics(tformunit(nt));

% Structure array of joint kinematics states and body kinematics states
j = repmat(robotics.state.kinematics(tformunit(nt)), 1, nj);
x = repmat(robotics.state.kinematics(tformunit(nt)), 1, nj);



%% Forward iteration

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
    xp = x(p);
  
  % Parent is world
  else
    xp = xw;
  
  end
  
  % Elastic joint transformation
  if isa(j_, 'robotics.joint.elastic.ElasticJoint')
    j(ij) = robotics.state.kinematics( ...
      cosseroots.kinematics.forward( ...
          mdl.Joint(ij) ...
        , t ...
        , x0, q(ij) ...
        , options ...
      ) ...
    );
  
  % Rigid joint transformation
  else
    j(ij) = robotics.state.kinematics( ...
      robotics.joint.kinematics.forward( ...
          mdl.Joint(ij) ...
        , t ...
        , xp, q(ij) ...
        , options ...
      ) ...
    );
    
  end
  
  % Child body transformation
  x(ij) = robotics.state.kinematics( ...
    robotics.rnea.kinematics.forward( ...
        xp, j(ij) ...
    ) ...
  );

end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
