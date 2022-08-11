function [F0Qa, F] = backward(mdl, t, x, q, fext, options)
%% BACKWARD Backward kinematics projection of a Locomotor
% 
% F0QA = BACKWARD(MDL, T, X, Q, FEXT) returns the systems actuation forces and
% moments F0QA = [ F0 ; QA ] X at time T given the bodies' kinematic states X
% and joint states Q, as well as external forces FEXT.
%
% [F0QA, F] = BACKWARD(___) also returns the forces and efforts F inside each
% joint.
%
% Inputs:
%
%   SYS                     Description of argument SYS
% 
%   T                       Description of argument T
% 
%   X                       Description of argument X
% 
%   Q                       Description of argument Q
% 
%   FEXT                    Description of argument FEXT
%
% Outputs:
%
%   F0QA                    Description of argument F0QA
%
%   F                       Description of argument F



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-10
% Changelog:
%   2022-08-10
%       * Pass `OPTIONS` structure down to joint kinematics functions
%   2022-08-08
%       * Initial release



%% Parse arguments

% BACKWARD(MDL, T, X, Q, FEXT)
% BACKWARD(MDL, T, X, Q, FEXT, OPTIONS)
narginchk(5, 6);

% BACKWARD(___)
% F0QA = BACKWARD(___)
% [F0QA, F] = BACKWARD(___)
nargoutchk(0, 2);

% BACKWARD(MDL, T, X, Q, FEXT)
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
              tform2quat(x(ij).g) ...
          ) ...
      ) ...
    ) * fext(:,ij);
  % Forces on joint I from the "free-body" forces
  Fij = robotics.dynamics.idm( ...
      mdl.Body(ij) ...
    , t ...
    , x(ij) ...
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
        , x(ij), q(ij), -F(ij).f ...
        , options ...
      ) ...
    );
  
  % Rigid joint transformation
  else
    Fjp(ij) = robotics.state.effort( ...
      robotics.joint.kinematics.backward( ...
          mdl.Joint(ij) ...
        , t ...
        , x(ij), q(ij), F(ij).f ...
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
