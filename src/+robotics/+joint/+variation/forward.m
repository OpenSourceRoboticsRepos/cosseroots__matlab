function y = forward(joint, t, k, q, vk, vq, options)
%% FORWARD Variation of the joint forward transformation
%
% Y = FORWARD(JOINT, T, K, Q, VK, VQ)
%
% Y = FORWARD(___, OPTIONS)
%
% Inputs:
%
%   JOINT                   Joint object.
% 
%   T                       Scalar time
%
%   K                      Kinematic state structure with fields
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
%   VK                      Kinematic variation state structure with fields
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

% FORWARD(JOINT, T, K, Q, VK, VQ)
% FORWARD(JOINT, T, K, Q, VK, VQ, OPTIONS)
narginchk(6, 7);

% FORWARD(___)
% Y = FORWARD(___)
nargoutchk(0, 1);

% FORWARD(JOINT, T, K, Q, VK, VQ)
if nargin < 7 || isempty(options)
  options = struct();
end



%% Algorithm

% Get model information of joint
S    = joint.S;
Sdot = joint.Sdot;

% Use new state extractor functions
vq_     = state2pos(vq);
vqdot_  = state2vel(vq);
vqddot_ = state2acc(vq);

% Variation of geometric transformation
vzeta   = S * vq_;

% Joint twist
veta    = S * vqdot_;

% Joint twist velocities
vetadot = Sdot * vqdot_ + ...
        + S    * vqddot_;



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
