function y = forward(joint, t, xp, qj, vxp, vqj)
%% FORWARD Variation of the joint forward transformation
%
% Y = FORWARD(JOINT, T, XKP, XJ, VXKP, VXJ)
%
% Inputs:
%
%   JOINT                   Joint object.
% 
%   T                       Scalar time
%
%   XP                     Kinematic state structure with fields
%                             g       7x1
%                             eta     6x1
%                             etadot  6x1
%                           of the joint's preceding body.
%
%   QJ                      Joint state structure of joint JOINT with fields
%                             q       Qx1
%                             qd      Qx1
%                             qddot   Qx1
%
%   VXP                     Kinematic variation state structure with fields
%                             zeta    6x1
%                             eta     6x1
%                             etadot  6x1
%                           of the joint's preceding body.
%
%   VQJ                     Joint variation state structure of joint JOINT with
%                           fields
%                             q       Qx1
%                             qd      Qx1
%                             qddot   Qx1



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-03
% Changelog:
%   2022-08-03
%       * Initial release



%% Parse arguments

% FORWARD(JOINT, T, XP, QJ, VXP, VQJ)
narginchk(6, 6);
% FORWARD(___)
% Y = FORWARD(___)
nargoutchk(0, 1);



%% Algorithm

% Get model information of joint
[~, S, Sdot] = robotics.joint.model(joint, qj);

% Variation of geometric transformation
vzeta   = S * vqj.q;

% Joint twist
veta    = S * vqj.qdot;

% Joint twist velocities
vetadot = Sdot * vqj.qdot + ...
        + S    * vqj.qddot;



%% Make Output

% Build state vector of this transformation
y = [ ...
  vzeta ; ...
  veta ; ...
  vetadot ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
