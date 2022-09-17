function kj = forward(joint, t, kp, q, options)
%% FORWARD Calculate the forward kinematic transformation of a Joint
%
% KR = FORWARD(JOINT, T, KP, Q) calculates the kinematic forward transformation
% KR of joint JOINT given its joint state Q relative to the parent body.
%
% Inputs:
%
%   JOINT                   Joint object.
% 
%   T                       Scalar time
%
%   KP                      Kinematic state structure with fields
%                             g       7xN
%                             eta     6xN
%                             etadot  6xN
%                           of the joint's preceding body.
%
%   Q                       Joint state structure with fields
%                             q       QxN
%                             qdot    QxN
%                             qddot   QxN
%                           of joint JOINT's state.
%
%   OPTIONS                 Options structure to parametrize some lower-level
%                           algorithms.
%
% Outputs:
%
%   KJ                      Kinematic state structure with fields
%                             g       7xN
%                             eta     6xN
%                             etadot  6xN
%                           of the joint's transformation with respect to the
%                           parent body's coordinate system given in coordinates
%                           of the joint's associated body.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-26
% Changelog:
%   2022-08-26
%       * Replace call to `ROBOTICS.JOINT.MODEL` by accessing the joint object
%       properties directly
%   2022-08-22
%       * Add support for arrays of states i.e., values over time
%   2022-07-29
%       * Initial release



%% Parse arguments

% FORWARD(JOINT, T, KP, Q)
% FORWARD(JOINT, T, KP, Q, OPTIONS)
narginchk(4, 5);

% FORWARD(___)
% YPJ = FORWARD(___)
nargoutchk(0, 3);

% FORWARD(JOINT, T, KP, Q)
if nargin < 5 || isempty(options)
  options = struct();
end



%% Algorithm

% Get model information of joint
S    = joint.S;
Sdot = joint.Sdot;

% Get components of state
q_     = state2pos(q);
qdot_  = state2vel(q);
qddot_ = state2acc(q);

% Transformation of joint
g = tform(joint, q_);

% Joint twist
eta    = S * qdot_;

% Joint twist velocities
etadot = Sdot * qdot_ + ...
        + S   * qddot_;



%% Make Output

% Build state vector of this transformation
kj = [ ...
  g ; ...
  eta ; ...
  etadot ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
