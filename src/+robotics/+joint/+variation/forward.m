function y = forward(joint, t, x, q, vx, vq, options)
%% FORWARD Variation of the joint forward transformation
%
% Y = FORWARD(JOINT, T, X, Q, VX, VQ)
%
% Y = FORWARD(___, OPTIONS)
%
% Inputs:
%
%   JOINT                   Joint object.
% 
%   T                       Scalar time
%
%   X                      Kinematic state structure with fields
%                             g       7x1
%                             eta     6x1
%                             etadot  6x1
%                           of the joint's preceding body.
%
%   Q                       Joint state structure of joint JOINT with fields
%                             q       Qx1
%                             qd      Qx1
%                             qddot   Qx1
%
%   VX                      Kinematic variation state structure with fields
%                             zeta    6x1
%                             eta     6x1
%                             etadot  6x1
%                           of the joint's preceding body.
%
%   VQ                      Joint variation state structure of joint JOINT with
%                           fields
%                             q       Qx1
%                             qd      Qx1
%                             qddot   Qx1
%
%   OPTIONS                 Options structure to parametrize some lower-level
%                           algorithms.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-03
% Changelog:
%   2022-08-03
%       * Initial release



%% Parse arguments

% FORWARD(JOINT, T, X, Q, VX, VQ)
% FORWARD(JOINT, T, X, Q, VX, VQ, OPTIONS)
narginchk(6, 7);

% FORWARD(___)
% Y = FORWARD(___)
nargoutchk(0, 1);

% FORWARD(JOINT, T, X, Q, VX, VQ)
if nargin < 7 || isempty(options)
  options = struct();
end



%% Algorithm

% Get model information of joint
[~, S, Sdot] = robotics.joint.model(joint, q);

% Variation of geometric transformation
vzeta   = S * vq.q;

% Joint twist
veta    = S * vq.qdot;

% Joint twist velocities
vetadot = Sdot * vq.qdot + ...
        + S    * vq.qddot;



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
