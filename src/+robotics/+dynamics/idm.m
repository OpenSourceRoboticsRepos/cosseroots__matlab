function F0Qa = idm(mdl, t, q, fext, options)
%% IDM Inverse dynamics model of a full SMMS
%
% IDM(MDL, T, Q, FEXT)
%
% IDM(MDL, T, Q, FEXT, OPTIONS)
%
% Inputs:
%
%   MDL                     System object.
% 
%   T                       Scalar time at which to evaluate the IDM.
%
%   Q                       Joint state structure with fields
%                             q       Qx1
%                             qdot    Qx1
%                             qddot   Qx1
% 
%   FEXT                    6xB array of external forces acting on the system's
%                           B bodies in world coordinates.
%
%   OPTIONS                 Options structure to parametrize some lower-level
%                           algorithms.
%
% Outputs:
%
%   F0                      6x1 vector of proximal forces on body 0 (left
%                           drone).



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-10
% Changelog:
%   2022-08-10
%       * Pass `OPTIONS` structure down to joint kinematics functions
%       * Change `FEXT` to be a simple 6xB array instead of a struct array
%   2022-08-01
%       * Initial release



%% Parse arguments

% IDM(MDL, T, Q, FEXT)
% IDM(MDL, T, Q, FEXT, OPTIONS)
narginchk(4, 5);

% F0 = IDM(___)
nargoutchk(0, 1);

% IDM(MDL, T, Q, FEXT)
if nargin < 5 || isempty(options)
  options = struct();
end



%% Setup

% Number of joints/bodies
nj = mdl.NJoints;

% World configuration
xw = mdl.World.X0;
F0 = zeros(6, 1);

% Unit state
x0 = robotics.state.kinematics();

% Structure array of joint kinematic transformations
j   = repmat(robotics.state.kinematics(), 1, nj);
% Structure array of body kinematic transformations
x   = repmat(robotics.state.kinematics(), 1, nj);
% Forces on joints
F   = repmat(robotics.state.effort(), 1, nj);
% Efforts from joints onto their parents and joint internal efforts
Fjp = repmat(robotics.state.effort(), 1, nj);



%% Forward Iteration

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
  
  % External force on body from world frame into body frame
  Fext = transpose( ...
      adg( ...
          quat2tform( ...
              tform2quat(x(ij).g) ...
          ) ...
      ) ...
    ) * fext(:,ij);
  
  % "Free-body" forces
  Fb = robotics.rnea.dynamics.idm( ...
      mdl.Body(ij) ...
    , t ...
    , x(ij) ...
  );
  
  % Forces on joint from body forces
  F(ij) = robotics.state.effort(Fb - Fext);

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
