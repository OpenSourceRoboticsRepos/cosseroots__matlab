function F0Qa = idm(mdl, t, q, fext, options)%#codegen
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
nj = mdl.NJoints;

% World configuration
kw = mdl.World.X0;

kUnit = makestate('Kinematics');

% Structure array of joint kinematics states and body kinematics states
kj_ = cell(1, nj);
kl_ = cell(1, nj);

% Split big joint state vector into smaller chunks per joint
q_ = arrayfun(@(ind) q([ ind.Q , ind.Qdot , ind.Qddot ]), mdl.Index, 'UniformOutput', false);

% Forces on joints F and internal joint actuation Qa;
 F_ = cell(1, nj);
Qa_ = cell(1, nj);



%% Forward iteration

% Forward recursion
for ij = 1:1:nj
  % Joint object
  jnt_ = mdl.Joint{ij};
  
  % Branch configuration
  brnch_ = mdl.Tree(ij);
  
  % Parent body's index
  prnt_ = brnch_.Parent;
  
  % Parent is world
  if prnt_ < 1
    kp_ = kw;
  
  % Parent is another body
  else
    kp_ = kl_{prnt_};
  
  end
  
  % Elastic joint transformation
  if isa(jnt_, 'robotics.joint.elastic.ElasticJoint')
    kj_{ij} = cosseroots.kinematics.forward( ...
        jnt_ ...
      , t ...
      , kUnit, q_{ij} ...
      , options ...
    );
  
  % Rigid joint transformation
  else
    kj_{ij} = robotics.joint.kinematics.forward( ...
        jnt_ ...
      , t ...
      , kp_, q_{ij} ...
      , options ...
    );
    
  end
  
  % Child body transformation
  kl_{ij} = robotics.rnea.kinematics.forward( ...
      brnch_, kp_, kj_{ij} ...
  );
  
  % External force on body from world frame into body frame
  Fext_ = transpose( ...
      adg( ...
          quat2tform( ...
              tform2quat(k2tform(kl_{ij})) ...
          ) ...
      ) ...
    ) * fext(:,ij);
  % Forces on joint I from the "free-body" forces
  Fij_ = robotics.rnea.dynamics.idm( ...
      mdl.Body{ij} ...
    , t ...
    , kl_{ij} ...
  );
  F_{ij} = Fij_ - Fext_;

end



%% Backward Iteration

% Backward recursion on body indices
for ij = nj:-1:1
  % Joint tree configuration
  brnch_ = mdl.Tree(ij);
  % Joint object
  jnt_ = mdl.Joint{ij};
  
  % Parent body's index
  prnt_ = brnch_.Parent;
  
  % Elastic joint transformation
  if isa(jnt_, 'robotics.joint.elastic.ElasticJoint')
    Fb_ = cosseroots.kinematics.backward( ...
        mdl.Joint{ij} ...
      , t ...
      , kl_{ij}, q_{ij}, -F_{ij} ...
      , options ...
    );
  
  % Rigid joint transformation
  else
    Fb_ = robotics.joint.kinematics.backward( ...
        mdl.Joint{ij} ...
      , t ...
      , kl_{ij}, q_{ij}, F_{ij} ...
      , options ...
    );
  
  end
  
  % Split return value of backward kinematics into forces and actuation
  Fjl_    = Fb_(1:6);
  Qa_{ij} = Fb_(7:end);
  
  % RNEA Backward kinematics
  % If joint is attached to a parent body, apply its forces to the associated
  % joint
  if prnt_ > 0
    F_{prnt_} = robotics.rnea.kinematics.backward(F_{prnt_}, Fjl_);
    
  end
  
end



%% Make Output

% Stack all internal joint actuations
F0Qa = cat(1, Qa_{:});


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
