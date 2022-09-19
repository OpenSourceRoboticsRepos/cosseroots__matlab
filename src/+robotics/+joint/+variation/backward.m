function [vF0, vQa] = backward(joint, t, k, q, F, vk, vq, vF, options)%#codegen
%% BACKWARD
%
% [VF0, QA] = BACKWARD(JOINT, T, K, Q, F, VK, VQ, VF)
%
% [VF0, QA] = BACKWARD(___, OPTIONS)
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
%                           of the joint's attached body.
%
%   Q                       Joint state structure of joint JOINT with fields
%                             q       Qx1
%                             qd      Qx1
%                             qddot   Qx1
%
%   F                       6x1 vector of forces on joint's succeeding body.
%
%   VK                      Kinematic variation state structure of body with
%                           fields
%                             zeta    6xV
%                             eta     6xV
%                             etadot  6xV
%
%   VQ                      Kinematic variation state structure of joint with
%                           fields
%                             q       QxV
%                             qdot    QxV
%                             qddot   QxV
%
%   VF                      6xV array of variation of forces on joint.
%
%   OPTIONS                 Options structure to parametrize some lower-level
%                           algorithms.
%
% Outputs:
%
%   F0                      6x1 vector of forces on the left side of the joint.
%
%   QA                      Qx1 vector of joint internal actuation forces.
%
%   VF0                     6xV vector of force variation son the left side of
%                           the joint.
%
%   VQA                     QxV vector of joint internal actuation force
%                           variations.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-01
% Changelog:
%   2022-08-01
%       * Initial release



%% Parse arguments

% BACKWARD(JOINT, T, K, Q, F, VK, VQ, VF)
% BACKWARD(JOINT, T, K, Q, F, VK, VQ, VF, OPTIONS)
narginchk(8, 9);

% BACKWARD(___)
% [VF0, VQA] = BACKWARD(___)
nargoutchk(2, 2);

% BACKWARD(JOINT, T, K, Q, F, VK, VQ, VF)
if nargin < 9 || isempty(options)
  options = struct();
end



%% Algorithm 

% Get model information of joint
S     = joint.S;

q_    = state2pos(q);
vq_   = state2pos(vq);

% Transformation of joint
g     = tform(joint, q_);

% Variation of geometric transformation
vzeta = S * vq_;



%% Make Output

% Variation of force transmitted by joint
vF0 = permute(adginv(g), [2, 1, 3]) * vF + ...
      + permute(adginv(g), [2, 1, 3]) * ( permute(-adaty(F), [2, 1, 3]) * vzeta );

% Variation of internal actuation of joint
vQa = transpose(S) * vF;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
