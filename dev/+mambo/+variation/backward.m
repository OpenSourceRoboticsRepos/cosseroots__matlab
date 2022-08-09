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
% Date: 2022-08-08
% Changelog:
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

% Forces on joints
F = repmat(robotics.state.effort(), 1, nj);
% External forces on bodies
% Fext = repmat(robotics.state.effort(), 1, nj);
Fext = nan(6, nj);

% Variation of joint transmitted and, X, Q, F, VX, VQ internal forces
vF   = repmat(robotics.state.variation.effort(), 1, nj);
vFjp = repmat(robotics.state.variation.effort(), 1, nj);



%% Forces on Joints

% Calculate only body forces on joints
for ij = 1:1:nj
  % External force on body in body frame
  Fext(:,ij) = transpose( ...
      adg( ...
          quat2tform( ...
              tform2quat(x(ij).g) ...
          ) ...
      ) ...
    ) * fext(ij).f;
  
  % Force on joint
  [Fij, vFij] = robotics.dynamics.tidm( ...
      mdl.Body(ij) ...
    , t ...
    , x(ij) ...
    , vx(ij) ...
  );
  
  F(ij) = robotics.state.effort(Fij);
  vF(ij) = robotics.state.variation.effort( ...
      vFij + ...
      - robotics.force.variation(ang2twist(twist2ang(vx(ij).zeta)), Fext(ij)) ...
  );
  
end



%% Variation of forces on Joints

% % Body 1: virtual body left
% [~, vxF1] = robotics.dynamics.tidm(mdl.Body(1), t, x(1), vx(1));
% vxF1 = vxF1 + ...
%       - cosseroots.variation.force(ang2twist(twist2ang(vx(1).zeta)), transpose(adg(quat2tform(tform2quat(x(1).g)))) * fext(1).f);
% vF(1) = robotics.state.variation.effort(vxF1);
% 
% % Body 2: virtual body right
% [~, vxF2] = robotics.dynamics.tidm(mdl.Body(2), t, x(2), vx(2));
% vxF2 = vxF2 + ...
%       - cosseroots.variation.force(ang2twist(twist2ang(vx(2).zeta)), transpose(adg(quat2tform(tform2quat(x(2).g)))) * fext(2).f);
% vF(2) = robotics.state.variation.effort(vxF2);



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
        -1 * cosseroots.variation.backward( ...
          mdl.Joint(ij) ...
        , t ...
        ,  x(ij),  q(ij),  -F(ij).f ...
        , vx(ij), vq(ij), -vF(ij).f ...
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
      ) ...
    );
  
  end
  
  % If body has a parent, apply force to parent's body
  if p ~= 0
    vF(p).f = vF(p).f + vFjp(ij).f;
    
  end
  
end

% % Joint 2: virtual body right to virtual body left (fixed/revolute)
% vFjp(2) = robotics.state.effort( ...
%   cosseroots.variation.backward( ...
%       mdl.Joint(2) ...
%     , t ...
%     ,  x(2),  q(2),  -F(2).f ...
%     ... , cosseroots.state.kinematics(),  q(2), -F(2).f ...
%     , vx(2), vq(2), -vF(2).f ...
%     ... , cosseroots.state.variation.kinematics(zeros(6, nv), zeros(6, nv), zeros(6, nv)), vq(2), -vF(2).f ...
%   ) ...
% );
% 
% % Apply force of joint 2 onto body 1
% vF(1).f = vF(1).f + vFjp(2).f;
% 
% 
% % Joint 1: free joint, project forces through
% vFjp(1) = robotics.state.effort( ...
%   robotics.joint.variation.backward( ...
%       mdl.Joint(1) ...
%     , t ...
%     ,  x(1),  q(1),  F(1).f ...
%     , vx(1), vq(1), vF(1).f ...
%   ) ...
% );



%% Make Output

% F0Qa = BACKWARD(___)
% Stack of all joint actuation forces
vF0Qa = -cat(1, vFjp.qa);
% vF0Qa = [ ...
%   vFjp(1).qa ; ...
%   vFjp(2).qa ; ...
% ];



end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
