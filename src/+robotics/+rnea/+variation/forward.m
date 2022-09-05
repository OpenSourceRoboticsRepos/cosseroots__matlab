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
vzeta   = adginv(k2tform(kj)) * vk2zeta(vkp) + ...
          + vk2zeta(vkj);

% Variation of twists
veta = ady(adginv(k2tform(kj)) * k2eta(kp)) * vk2zeta(vkj) + ...
        + adginv(k2tform(kj)) * vk2eta(vkp) + ...
        + vk2eta(vkj);

% Variation of twist velocities
vetadot = ady(adginv(k2tform(kj)) * k2etadot(kp)) * vk2zeta(vkj) + adginv(k2tform(kj)) * vk2etadot(vkp) + ...
          - ady(k2eta(kj)) * veta + ady( adginv(k2tform(kj)) * k2eta(kp) + k2eta(kj) ) * vk2eta(vkj) + ...
          + vk2etadot(vkj);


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
