function F0 = idm(sys, t, xk, xj, F4, options)
%% IDM Inverse dynamics model of the whole system
%
% IDM(SYS, T, XK, XJ, F4)
%
% IDM(SYS, T, XK, XJ, F4, OPTIONS)
%
% Inputs:
%
%   SYS                     System object.
% 
%   T                       Scalar time at which to evaluate the IDM.
%
%   XK                      Kinematic state structure with fields
%                             g       7x1
%                             eta     6x1
%                             etadot  6x1
%
%   XJ                      Joint state structure with fields
%                             q       Qx1
%                             qd      Qx1
%                             qddot   Qx1
% 
%   F4                      6x1 vector of distal forces in world frame on body 4
%                           (right drone).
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
% Date: 2022-08-01
% Changelog:
%   2022-08-01
%       * Initial release



%% Parse arguments

% IDM(SYS, T, XK, XJ, F4)
% IDM(SYS, T, XK, XJ, F4, OPTIONS)
narginchk(5, 6);

% F0 = IDM(___)
nargoutchk(0, 1);



%% Initialization

% Body 1: drone left
xk1 = cosseroots.state.kinematics();
xk2 = cosseroots.state.kinematics();
xk3 = cosseroots.state.kinematics();
xk4 = cosseroots.state.kinematics();

% Forces on each body
xf1 = cosseroots.state.effort();
xf2 = cosseroots.state.effort();
xf3 = cosseroots.state.effort();
xf4 = cosseroots.state.effort();



%% Forward Projection

% World state
xk0 = cosseroots.state.kinematics( ...
    tformunit() ...
  , twistunit() ...
  , twistunit() ...
);

% Joint 1: world to drone left
xj1 = cosseroots.state.kinematics( ...
  robotics.joint.forward( ...
      sys.joint{1} ...
    , t ...
    , xk0 ...
    , xj(1) ...
  ) ...
);

% Body 1: drone left
xk1.g      = tmat2tform(tform2tmat(xk0.g) * tform2tmat(xj1.g));
xk1.eta    = adginv(xj1.g) *                               xk0.eta  + xj1.eta;
xk1.etadot = adginv(xj1.g) * ( xk0.etadot + ady(xj1.eta) * xk0.eta) + xj1.etadot;
xf1        = cosseroots.state.effort(robotics.dynamics.idm(sys.body(1), xk1));

% Joint 2: left drone to virtual body left (fixed/revolute)
xj2 = cosseroots.state.kinematics( ...
  robotics.joint.forward( ...
      sys.joint{2} ...
    , t ...
    , xk1 ...
    , xj(2) ...
  ) ...
);

% Body 2: virtual body left
xk2.g      = tmat2tform(tform2tmat(xk1.g) * tform2tmat(xj2.g));
xk2.eta    = adginv(xj2.g) *                               xk1.eta  + xj2.eta;
xk2.etadot = adginv(xj2.g) * ( xk1.etadot + ady(xj2.eta) * xk1.eta) + xj2.etadot;
xf2        = cosseroots.state.effort(robotics.dynamics.idm(sys.body(2), xk2));

% Joint 3: virtual body left to virtual body right (rod)
xj3 = cosseroots.state.kinematics( ...
  cosseroots.kinematics.forward( ...
      sys.joint{3} ...
    , t ...
    , xk2 ...
    , xj(3) ...
  ) ...
);

% Body 3: virtual body right
xk3.g      = tmat2tform(tform2tmat(xk2.g) * tform2tmat(xj3.g));
xk3.eta    = adginv(xj3.g) *                               xk2.eta  + xj3.eta;
xk3.etadot = adginv(xj3.g) * ( xk2.etadot + ady(xj3.eta) * xk2.eta) + xj3.etadot;
xf3        = cosseroots.state.effort(robotics.dynamics.idm(sys.body(3), xk3));

% Joint 4: virtual body right to drone right (fixed/revolute)
xj4 = cosseroots.state.kinematics( ...
  robotics.joint.forward( ...
      sys.joint{4} ...
    , t ...
    , xk3 ...
    , xj(4) ...
  ) ...
);

% Body 4: drone right
xk4.g      = tmat2tform(tform2tmat(xk3.g) * tform2tmat(xj4.g));
xk4.eta    = adginv(xj4.g) *                               xk3.eta  + xj4.eta;
xk4.etadot = adginv(xj4.g) * ( xk3.etadot + ady(xj4.eta) * xk3.eta) + xj4.etadot;
xf4        = cosseroots.state.effort(robotics.dynamics.idm(sys.body(4), xk4));
% Apply external force to body 4
xf4.f      = xf4.f - transpose(adg(quat2tform(tform2quat(xk4.g)))) * F4;



%% Backward Projection

% Joint 4: virtual body right to drone right (fixed/revolute)
xfj4 = cosseroots.state.effort(robotics.joint.backward(sys.joint{4}, t, xk4, xj(4), xf4.f));
% Apply force of joint 4 onto body 3
xf3.f = xf3.f + xfj4.f;

% Joint 3: virtual body left to virtual body right (rod)
xfj3 = cosseroots.state.effort(cosseroots.kinematics.backward(sys.joint{3}, t, xk3, xj(3), -xf3.f));
% Apply force of joint 3 onto body 2
xf2.f = xf2.f + xfj3.f;

% Joint 2: drone left to virtual body left (fixed/revolute)
xfj2 = cosseroots.state.effort(robotics.joint.backward(sys.joint{2}, t, xk2, xj(2), xf2.f));
% Apply force of joint 2 onto body 1
xf1.f = xf1.f + xfj2.f;

% Joint 1: free joint, project forces through
xfj0 = cosseroots.state.effort(robotics.joint.backward(sys.joint{1}, t, xk1, xj(1), xf1.f));

% Stack everything
F0 = [ ...
  xfj0.qa ; ...
  xfj2.qa ; ...
  xfj3.qa ; ...
  xfj4.qa ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
