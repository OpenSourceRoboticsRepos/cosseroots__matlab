function [F0, Qa] = backward(joint, t, k, q, F, options)%#codegen
%% BACKWARD Evaluate the kinematic backward transformation of a rigid joint
%
% [F0, QA] = BACKWARD(JOINT, T, K, Q, F) calculates the kinematic backward
% transformation F0QA = [ F0 ; QA ] of joint JOINT given its joint state Q and
% its child body's state K. The forces F acting on the joint are transformed
% into the parent body's coordinate system yielding F0, as well as the internal
% actuation QA;
%
% Inputs:
%
%   JOINT                   Joint object.
% 
%   T                       Scalar time
%
%   K                       Kinematic state structure with fields
%                             g       7x1
%                             eta     6x1
%                             etadot  6x1
%                           of the joint's succeeding body.
%
%   Q                       Joint state structure with fields
%                             q       Qx1
%                             qdot    Qx1
%                             qddot   Qx1
%                           of joint JOINT's state.
%
%   F                       6x1 vector of forces on joint's succeeding body.
%
% Outputs:
%
%   F0                      6x1 vector of forces on the left side of the joint.
%
%   QA                      Qx1 vector of joint internal actuation forces.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-10
% Changelog:
%   2022-08-10
%       * Change input argument names
%   2022-08-08
%       * Add input argument `OPTIONS`
%   2022-08-01
%       * Initial release



%% Parse arguments

% BACKWARD(JOINT, T, K, Q, F)
% BACKWARD(JOINT, T, K, Q, F, OPTIONS)
narginchk(5, 6);

% BACKWARD(___)
% [F0, QA] = BACKWARD(___)
nargoutchk(2, 2);

% BACKWARD(JOINT, T K, Q, F)
if nargin < 6 || isempty(options)
  options = struct();
end



%% Algorithm

% Get model information of joint
S    = joint.S;

% Transformation of joint
g = tform(joint, state2pos(q));



%% Make Output

F0 = transpose(adginv(g)) * F;
Qa = transpose(S) * F;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
