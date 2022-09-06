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

% Number of ...
nt = numel(t);
nj = mdl.NJoints;

% World configuration
kw = mdl.World.X0;
k0 = robotics.state.kinematics(tformunit(nt));
F0 = zeros(6, 1);

% Structure array of joint kinematics states and body kinematics states
j = zeros(7 + 6 + 6, nj);
k = zeros(7 + 6 + 6, nj);

% Split big joint state vector into smaller chunks per joint
qj = arrayfun(@(ind) q([ ind.Q , ind.Qdot , ind.Qddot ]), mdl.Index, 'UniformOutput', false);

% Forces on joints F and internal joint actuation Qa;
F  = zeros(6, nj);
Qa = cell(1, nj);

% Efforts from joints onto their parents and internal efforts
Fjp = zeros(6, nj);



%% Forward iteration

% Forward recursion
for ij = 1:1:nj
  % Joint object
  j_ = mdl.Joint{ij};
  
  % State vector of joint
  q_ = qj{ij};
  
  % Branch configuration
  b_ = mdl.Tree(ij);
  
  % Parent body's index
  p_ = b_.Parent;
  
  % Parent is world
  if p_ < 1
    kp_ = kw;
  
  % Parent is another body
  else
    kp_ = k(:,p_);
  
  end
  
  % Elastic joint transformation
  if isa(j_, 'robotics.joint.elastic.ElasticJoint')
    j(:,ij) = robotics.state.kinematics( ...
      cosseroots.kinematics.forward( ...
          j_ ...
        , t ...
        , k0, q_ ...
        , options ...
      ) ...
    );
  
  % Rigid joint transformation
  else
    j(:,ij) = robotics.state.kinematics( ...
      robotics.joint.kinematics.forward( ...
          j_ ...
        , t ...
        , kp_, q_ ...
        , options ...
      ) ...
    );
    
  end
  
  % Child body transformation
  k(:,ij) = robotics.state.kinematics( ...
    robotics.rnea.kinematics.forward( ...
        b_, kp_, j(:,ij) ...
    ) ...
  );
  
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



%% Backward Iteration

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
  Fjp(:,ij) = Fb_([1,2,3,4,5,6]);
  Qa{ij}    = Fb_(7:end);
  
  % RNEA Backward kinematics
  % If body's parent is world, apply force to world
  if p_ < 1
    F0 = F0 + Fjp(:,ij);
    
  % Else if body has a parent, apply the joint's transmitted force to it
  else
    F(:,p_) = robotics.rnea.kinematics.backward(F(:,p_), Fjp(:,ij));
    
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


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
