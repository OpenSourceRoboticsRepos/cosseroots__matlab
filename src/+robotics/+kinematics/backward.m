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

% Forces on joints
F   = repmat(robotics.state.effort(), 1, nj);
% Efforts from joints onto their parents and internal efforts
Fjp = repmat(robotics.state.effort(), 1, nj);



%% Forces on Joints

% Calculate only body forces on joints
for ij = 1:1:nj
  % External force on body from world frame into body frame
  Fext = transpose( ...
      adg( ...
          quat2tform( ...
              tform2quat(k2tform(k(ij))) ...
          ) ...
      ) ...
    ) * fext(:,ij);
  % Forces on joint I from the "free-body" forces
  Fij = robotics.dynamics.idm( ...
      mdl.Body(ij) ...
    , t ...
    , k(ij) ...
  );
  F(ij) = robotics.state.effort(Fij - Fext);
  
end



%% Backward Projection

% Backward recursion on body indices
for ij = nj:-1:1
  % Joint tree configuration
  jt = mdl.Tree(ij);
  % Joint object
  j_ = mdl.Joint(ij);
  
  % Parent body's index
  p = jt.Parent;
  
  % Elastic joint transformation
  if isa(j_, 'robotics.joint.elastic.ElasticJoint')
    Fjp(ij) = robotics.state.effort( ...
        cosseroots.kinematics.backward( ...
          mdl.Joint(ij) ...
        , t ...
        , k(ij), q(ij), -F(ij).f ...
        , options ...
      ) ...
    );
  
  % Rigid joint transformation
  else
    Fjp(ij) = robotics.state.effort( ...
      robotics.joint.kinematics.backward( ...
          mdl.Joint(ij) ...
        , t ...
        , k(ij), q(ij), F(ij).f ...
        , options ...
      ) ...
    );
  
  end
  
  % RNEA Backward kinematics
  % If body has a parent, apply force to parent's body
  if p ~= 0
    F(p).f = robotics.rnea.kinematics.backward(F(p).f, Fjp(ij).f);
    
  % Else, apply transmitted force to world
  else
    F0 = F0 + Fjp(ij).f;
    
  end
  
end



%% Make Output

% Floating base: stack all internal joint actuations
if mdl.FloatingBase
  F0Qa = cat(1, Fjp.qa);

% Fixed base: stack base forces and joint actuation forces
else
  F0Qa = cat(1, F0, Fjp.qa);
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
