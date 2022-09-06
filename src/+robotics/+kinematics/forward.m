function [k, j] = forward(mdl, t, q, options)
%% FORWARD Forward kinematics projection of a kinematic tree.
% 
% K = FORWARD(MDL, T, Q) returns the joints' absolute kinematics states K at
% time T given the system's joint states Q.
%
% K = FORWARD(___, OPTIONS) passes additional options to underlying kinematics
% algorithms.
% 
% [K, J] = FOWARD(___) also returns each joint's local kinematic transformation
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
%   K                       Structure array of joint kinematic states with
%                           fields
%                             g       6xN
%                             eta     6xN
%                             etadot  6xN
%
%   J                       Structure array of joints' local kinematics with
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
% K = FORWARD(___)
% [K, J] = FORWARD(___)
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
kw = mdl.World.X0;
k0 = robotics.state.kinematics(tformunit(nt));

% Structure array of joint kinematics states and body kinematics states
j = repmat(robotics.state.kinematics(tformunit(nt)), 1, nj);
k = repmat(robotics.state.kinematics(tformunit(nt)), 1, nj);

j = cell(1, nj);
k = cell(1, nj);


%% Forward iteration

% Forward recursion
for ij = 1:1:nj
  % Joint object
  j_ = mdl.Joint{ij};
  
  % Indices of joint's states
  ind_ = mdl.Index(ij);
  
  % State vector of joint
  q_ = q([ ind_.Q , ind_.Qdot , ind_.Qddot ]);
  
  % Joint tree configuration
  jt = mdl.Tree(ij);
  
  % Parent body's index
  p = jt.Parent;
  
  % Parent is another body
  if p ~= 0
    kp = k{p};
  
  % Parent is world
  else
    kp = kw;
  
  end
  
  % Elastic joint transformation
  if isa(j_, 'robotics.joint.elastic.ElasticJoint')
    j{ij} = robotics.state.kinematics( ...
      cosseroots.kinematics.forward( ...
          j_ ...
        , t ...
        , k0, q_ ...
        , options ...
      ) ...
    );
  
  % Rigid joint transformation
  else
    j{ij} = robotics.state.kinematics( ...
      robotics.joint.kinematics.forward( ...
          j_ ...
        , t ...
        , kp, q_ ...
        , options ...
      ) ...
    );
    
  end
  
  % Child body transformation
  k{ij} = robotics.state.kinematics( ...
    robotics.rnea.kinematics.forward( ...
        jt, kp, j{ij} ...
    ) ...
  );

end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
