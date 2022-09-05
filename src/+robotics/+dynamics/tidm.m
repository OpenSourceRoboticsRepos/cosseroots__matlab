function [F0Qa, vF0Qa] = tidm(mdl, t, q, fext, vq, options)
%% TIDM Tangent of inverse dynamics model of a full SMMS
%
% [F0QA, VF0QA] = TIDM(MDL, T, Q, FEXT, VQ)
%
% [F0QA, VF0QA] = TIDM(MDL, T, Q, FEXT, VQ, OPTIONS)
%
% Inputs:
%
%   MDL                     Model object.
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
%   Q                       Joint state structure with fields
%                             q       QxV
%                             qdot    QxV
%                             qddot   QxV
%
%   OPTIONS                 Options structure to parametrize some lower-level
%                           algorithms.
%
% Outputs:
%
%   F0QA                    (6+Q)x1 vector F0QA = [ F0 ; QA ] of forces F0
%                           acting on the floating base and QA of net internal
%                           actuation forces on each joint.
%
%   VF0QA                   (6+Q)xV array VF0QA = [ VF0 ; VQA ] of variation of
%                           floating-base forces VF0 and of variation of joint
%                           actuation forces VQA.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-10
% Changelog:
%   2022-08-10
%       * Pass `OPTIONS` structure down to joint kinematics functions
%       * Change `FEXT` to be a simple 6xB array instead of a struct array
%   2022-08-03
%       * Initial release



%% Parse arguments

% TIDM(MDL, T, Q, FEXT, VQ)
% TIDM(MDL, T, Q, FEXT, VQ, OPTIONS)
narginchk(5, 6);

% [F0QA, VF0QA] = TIDM(___)
nargoutchk(2, 2);

% TIDM(MDL, T, Q, FEXT, VQ)
if nargin < 6 || isempty(options)
  options = struct();
end



%% Setup

% Number of ...
nj = mdl.NJoints;
nv = mdl.NV;

% World configuration
 kw = mdl.World.X0;
vkw = mdl.World.vX0;
 F0 = zeros(6, 1);
vF0 = zeros(6, nv);

% Unit state
 k0 = robotics.state.kinematics();
vk0 = robotics.state.variation.kinematics(zeros(6, nv));

% Structure array of joint kinematic transformations and their variations
 j = repmat(robotics.state.kinematics(), 1, nj);
vj = repmat(robotics.state.variation.kinematics(), 1, nj);
% Structure array of body kinematic transformations and their variations
 k = repmat(robotics.state.kinematics(), 1, nj);
vk = repmat(robotics.state.variation.kinematics(), 1, nj);

% Forces on joints
 F   = repmat(robotics.state.effort(), 1, nj);
vF   = repmat(robotics.state.variation.effort(), 1, nj);
% Efforts from joints onto their parents and joint internal efforts
 Fjp = repmat(robotics.state.effort(), 1, nj);
vFjp = repmat(robotics.state.variation.effort(), 1, nj);



%% Forward Iteration

% Forward recursion
for ij = 1:1:nj
  % Joint object
  j_ = mdl.Joint{ij};
  
  % Joint tree configuration
  jt = mdl.Tree(ij);
  
  % Parent body's index
  p = jt.Parent;
  
  % Parent is another body
  if p ~= 0
     kp =  k(p);
    vkp = vk(p);
  
  % Parent is world
  else
     kp =  kw;
    vkp = vkw;
  
  end
  
  % Elastic joint transformation
  if isa(j_, 'robotics.joint.elastic.ElasticJoint')
    j(ij) = robotics.state.kinematics( ...
      cosseroots.kinematics.forward( ...
          j_ ...
        , t ...
        , k0, q(ij) ...
        , options ...
      ) ...
    );
    
    vj(ij) = robotics.state.variation.kinematics( ...
      cosseroots.variation.forward( ...
          j_ ...
        , t ...
        ,  k0,  q(ij) ...
        , vk0, vq(ij) ...
        , options ...
      ) ...
    );
  
  % Rigid joint transformation
  else
    j(ij) = robotics.state.kinematics( ...
      robotics.joint.kinematics.forward( ...
          j_ ...
        , t ...
        , kp, q(ij) ...
        , options ...
      ) ...
    );
    
    vj(ij) = robotics.state.variation.kinematics( ...
      robotics.joint.variation.forward( ...
          j_ ...
        , t ...
        ,  kp,  q(ij) ...
        , vkp, vq(ij) ...
        , options ...
      ) ...
    );
    
  end
  
  % Body transformation
  k(ij) = robotics.state.kinematics( ...
    robotics.rnea.kinematics.forward( ...
        jt, kp, j(ij) ...
    ) ...
  );
  
  % Variation of body transformation
  vk(ij) = robotics.state.variation.kinematics( ...
    robotics.rnea.variation.forward( ...
        jt ...
       , kp,  j(ij) ...
      , vkp, vj(ij) ...
    ) ...
  );
  
  % External force on body in body frame and its variation thereof
  Fext = transpose( ...
      adg( ...
          quat2tform( ...
              tform2quat(k(ij).g) ...
          ) ...
      ) ...
    ) * fext(:,ij);
  vFext = robotics.force.variation(ang2twist(twist2ang(vk2zeta(vk(ij)))), Fext);
  
  % "Free-body" forces
  [Fb, vFb] = robotics.rnea.dynamics.tidm( ...
      mdl.Body{ij} ...
    , t ...
    , k(ij) ...
    , vk(ij) ...
  );
  
  % Forces on joint from body forces and variation thereof
   F(ij) = robotics.state.effort(Fb - Fext);
  vF(ij) = robotics.state.variation.effort(vFb - vFext);

end



%% Backward Projection

% Backward recursion on body indices
for ij = nj:-1:1
  % Joint tree configuration
  jt = mdl.Tree(ij);
  % Joint object
  j_ = mdl.Joint{ij};
  
  % Parent body's index
  p = jt.Parent;
  
  % Elastic joint transformation
  if isa(j_, 'robotics.joint.elastic.ElasticJoint')
    Fjp(ij) = robotics.state.effort( ...
        cosseroots.kinematics.backward( ...
          j_ ...
        , t ...
        , k(ij), q(ij), -F(ij).f ...
        , options ...
      ) ...
    );
    
    vFjp(ij) = robotics.state.variation.effort( ...
        cosseroots.variation.backward( ...
          j_ ...
        , t ...
        ,  k(ij),  q(ij),  -F(ij).f ...
        , vk(ij), vq(ij), -vF(ij).f ...
        , options ...
      ) ...
    );
  
  % Rigid joint transformation
  else
    Fjp(ij) = robotics.state.effort( ...
      robotics.joint.kinematics.backward( ...
          j_ ...
        , t ...
        , k(ij), q(ij), F(ij).f ...
        , options ...
      ) ...
    );
    
    vFjp(ij) = robotics.state.variation.effort( ...
      robotics.joint.variation.backward( ...
          j_ ...
        , t ...
        ,  k(ij),  q(ij),  F(ij).f ...
        , vk(ij), vq(ij), vF(ij).f ...
        , options ...
      ) ...
    );
  
  end
  
  % RNEA Backward kinematics
  % If body has a parent, apply force to parent's body
  if p ~= 0
     F(p).f = robotics.rnea.kinematics.backward(F(p).f,  Fjp(ij).f);
    vF(p).f = robotics.rnea.variation.backward(vF(p).f, vFjp(ij).f);
    
  % Else, apply transmitted force to world
  else
     F0 =  F0 +  Fjp(ij).f;
    vF0 = vF0 + vFjp(ij).f;
    
  end
  
end



%% Make Output

% [F0QA, VF0QA] = BACKWARD(___)

% Floating base
if mdl.FloatingBase
  % Stack all internal joint actuations
   F0Qa = cat(1,  Fjp.qa);
  % Stack of all variations of joint actuation forces
  vF0Qa = cat(1, vFjp.qa);

% Fixed base
else
  % Stack all internal joint actuations
   F0Qa = cat(1,  F0,  Fjp.qa);
  % Stack of all variations of joint actuation forces
  vF0Qa = cat(1, vF0, vFjp.qa);
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
