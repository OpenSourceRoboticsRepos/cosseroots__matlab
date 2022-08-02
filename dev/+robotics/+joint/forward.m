function y = forward(joint, t, xkp, xj)
%% FORWARD
%
% Y = FORWARD(JOINT, T, XKP, XJ)
%
% Inputs:
%
%   JOINT                   Joint object.
% 
%   T                       Scalar time
%
%   XKP                     Kinematic state structure with fields
%                             g       7x1
%                             eta     6x1
%                             etadot  6x1
%                           of the joint's preceding body.
%
%   XJ                      Joint state structure with fields
%                             q       Qx1
%                             qd      Qx1
%                             qddot   Qx1
%                           of joint JOINT's state.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-07-29
% Changelog:
%   2022-07-29
%       * Initial release



%% Parse arguments

% FORWARD(JOINT, T, XKP, XJ)
narginchk(4, 4);
% FORWARD(___)
% Y = FORWARD(___)
nargoutchk(0, 1);



%% Algorithm

% Get model information of joint
[g, S] = robotics.joint.model(joint, xj);

% Twist of joint
eta = S * xj.qdot;

% Twist velocity of joint
etadot = S * xj.qddot + ...
        + ady(xkp.eta) * eta;

% Build state vector of this transformation
y = [ ...
  g ; ...
  eta ; ...
  etadot ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
