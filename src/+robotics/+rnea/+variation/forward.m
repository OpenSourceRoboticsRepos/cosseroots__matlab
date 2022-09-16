function vk = forward(b, kp, kj, vkp, vkj)
%% FORWARD Variation of forward kinematics of the RNEA to calculate child variation
%
% VK = FORWARD(B, KP, KJ, VKP, VKJ) calculates the variation of the kinematic
% state VK of the joint's right side parent kinematic state KP, its parent
% kinematic variation state VKP, the joint kinematic state KJ, and the joint
% kinematic variation state VKJ.
%
% Inputs:
%
%   B                       Branch structure with fields
%                             Parent    1x1
%                             Child     1x1
%
%   KP                      Kinematic state structure of parent body with fields
%                             g       7x1
%                             eta     6x1
%                             etadot  6x1
%
%   KJ                      Kinematic state structure of joint with fields
%                             g       7x1
%                             eta     6x1
%                             etadot  6x1
%
%   VKP                     Variation of kinematic state structure of parent
%                           body with fields
%                             zeta    6x1
%                             eta     6x1
%                             etadot  6x1
%
%   VKJ                     Variation of kinematic state structure of joint with
%                           fields
%                             zeta    6x1
%                             eta     6x1
%                             etadot  6x1
%
% Outputs:
%
%   VK                      Variation of kinematic state of joint's right side
%                           defined as
%                             Y = [ ZETA ; ETA ; ETADOT ]



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-30
% Changelog:
%   2022-08-30
%       * Add argument `B` of branch structure
%   2022-08-03
%       * Initial release



%% Parse arguments

% FORWARD(B, KP, KJ, VKP, VKJ)
narginchk(5, 5);

% FORWARD(___)
% VK = FORWARD(___)
nargoutchk(0, 1);



%% Algorithm

% Variation of position
vzeta   = adginv(state2pos(kj)) * state2pos(vkp) + ...
          + state2pos(vkj);

% Variation of twists
veta = ady(adginv(state2pos(kj)) * state2vel(kp)) * state2pos(vkj) + ...
        + adginv(state2pos(kj)) * state2vel(vkp) + ...
        + state2vel(vkj);

% Variation of twist velocities
vetadot = ady(adginv(state2pos(kj)) * state2acc(kp)) * state2pos(vkj) + adginv(state2pos(kj)) * state2acc(vkp) + ...
          - ady(state2vel(kj)) * veta + ady( adginv(state2pos(kj)) * state2vel(kp) + state2vel(kj) ) * state2vel(vkj) + ...
          + state2acc(vkj);


%% Make Output

% Stack state vector
vk = [ ...
  vzeta ; ...
  veta ; ...
  vetadot ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
