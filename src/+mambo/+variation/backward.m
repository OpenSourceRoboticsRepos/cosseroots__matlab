function vF0Qa = backward(mdl, t, x, q, fext, vx, vq, options)
%% BACKWARD Variation of backward projection of a Locomotor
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
%   VX                      Description of argument VX
% 
%   VQ                      Description of argument VQ
% 
%   OPTIONS                 Description of argument OPTIONS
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

% BACKWARD(SYS, T, X, Q, F, VX, VQ)
% BACKWARD(SYS, T, X, Q, F, VX, VQ, OPTIONS)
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

% Variation of joint transmitted and, X, Q, F, VX, VQ internal forces
vF   = repmat(robotics.state.variation.effort(), 1, nj);
vFjp = repmat(robotics.state.variation.effort(), 1, nj);



%% Forces on Joints

% Calculate only body forces on joints
for ij = 1:1:nj
  % External force on body in body frame
  Fext = transpose( ...
      adg( ...
          quat2tform( ...
              tform2quat(x(ij).g) ...
          ) ...
      ) ...
    ) * fext(:,ij);
  vFext = robotics.force.variation(ang2twist(twist2ang(vx(ij).zeta)), Fext);
  
  % Force on joint
  [Fij, vFij] = robotics.dynamics.tidm( ...
      mdl.Body(ij) ...
    , t ...
    , x(ij) ...
    , vx(ij) ...
  );
  
   F(ij) = robotics.state.effort(Fij - Fext);
  vF(ij) = robotics.state.variation.effort(vFij - vFext);
  
end



%% Algorithm

% Backward variation
for ij = nj:-1:1
  % Joint tree configuration
  jt = mdl.Tree(ij);
  % Joint object
  j_ = mdl.Joint(ij);
  
  % Parent body's index
  p = jt.Parent;
  
  % Elastic joint transformation
  if isa(j_, 'robotics.joint.elastic.ElasticJoint')
    vFjp(ij) = robotics.state.variation.effort( ...
        cosseroots.variation.backward( ...
          mdl.Joint(ij) ...
        , t ...
        ,  x(ij),  q(ij),  -F(ij).f ...
        , vx(ij), vq(ij), -vF(ij).f ...
        , options ...
      ) ...
    );
  
  % Rigid joint transformation
  else
    vFjp(ij) = robotics.state.variation.effort( ...
      robotics.joint.variation.backward( ...
          mdl.Joint(ij) ...
        , t ...
        ,  x(ij),  q(ij),  F(ij).f ...
        , vx(ij), vq(ij), vF(ij).f ...
        , options ...
      ) ...
    );
  
  end
  
  % RNEA Backward kinematics
  % If body has a parent, apply variation of force to parent's body
  if p ~= 0
    vF(p).f = robotics.rnea.kinematics.backward(vF(p).f, vFjp(ij).f);
  
  % Else, apply transmitted force to world
  else
    vF0 = vF0 + vFjp(ij).f;
    
  end
  
end



%% Make Output


% Floating base: stack all internal joint actuations
if mdl.FloatingBase
  vF0Qa = cat(1, vFjp.qa);

% Fixed base: stack base forces and joint actuation forces
else
  vF0Qa = cat(1, vF0, vFjp.qa);
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
