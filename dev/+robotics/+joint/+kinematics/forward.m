function ypj = forward(joint, t, xp, qj)
%% FORWARD Calculate the forward kinematic transformation of a Joint
%
% XPJ = FORWARD(JOINT, T, XP, QJ) calculates the kinematic forward
% transformation XPJ of joint JOINT given its joint state QJ relative to the
% parent body.
%
% Inputs:
%
%   JOINT                   Joint object.
% 
%   T                       Scalar time
%
%   XP                      Kinematic state structure with fields
%                             g       7x1
%                             eta     6x1
%                             etadot  6x1
%                           of the joint's preceding body.
%
%   QJ                      Joint state structure with fields
%                             q       Qx1
%                             qdot    Qx1
%                             qddot   Qx1
%                           of joint JOINT's state.
%
% Outputs:
%
%   XPJ                     Kinematic state structure with fields
%                             g       7x1
%                             eta     6x1
%                             etadot  6x1
%                           of the joint's transformation with respect to the
%                           parent body's coordinate system given in coordinates
%                           of the joint's associated body.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-07-29
% Changelog:
%   2022-07-29
%       * Initial release



%% Parse arguments

% FORWARD(JOINT, T, XP, QJ)
narginchk(4, 4);
% FORWARD(___)
% YPJ = FORWARD(___)
nargoutchk(0, 3);



%% Algorithm

% Get model information of joint
[g, S, Sdot] = robotics.joint.model(joint, qj);

% Joint twist
eta    = S * qj.qdot;

% Joint twist velocities
etadot = Sdot * qj.qdot + ...
        + S   * qj.qddot;



%% Make Output

% Build state vector of this transformation
ypj = [ ...
  g ; ...
  eta ; ...
  etadot ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
