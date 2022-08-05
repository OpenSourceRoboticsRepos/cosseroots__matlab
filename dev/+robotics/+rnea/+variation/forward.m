function vxc = forward(xp, xj, vxp, vxj)
%% FORWARD Variation of forward kinematics of the RNEA to calculate child variation
%
% VXC = FORWARD(XP, XJ, VKP, VXJ) calculates the variation of the kinematic
% state VXC of body C given its parent kinematic state XP, its parent kinematic
% variation state XVP, the joint kinematic state XJ, and the joint kinematic
% variation state VXJ.
%
% Inputs:
%
%   XP                      Kinematic state structure of parent body with fields
%                             g       7x1
%                             eta     6x1
%                             etadot  6x1
%
%   XJ                      Kinematic state structure of joint with fields
%                             g       7x1
%                             eta     6x1
%                             etadot  6x1
%
%   VXP                     Variation of kinematic state structure of parent
%                           body with fields
%                             zeta    6x1
%                             eta     6x1
%                             etadot  6x1
%
%   VXJ                     Variation of kinematic state structure of joint with
%                           fields
%                             zeta    6x1
%                             eta     6x1
%                             etadot  6x1
%
% Outputs:
%
%   Y                       Variation of kinematic state of body defined as
%                             Y = [ ZETA ; ETA ; ETADOT ]



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-03
% Changelog:
%   2022-08-03
%       * Initial release



%% Parse arguments

% FORWARD(XP, XJ, VXP, VXJ)
narginchk(4, 4);

% FORWARD(___)
% Y = FORWARD(___)
nargoutchk(0, 1);



%% Algorithm

% Variation of position
vzeta   = adginv(xj.g) * vxp.zeta + ...
        + vxj.zeta;

% Variation of twists
veta    = adginv(xj.g) *                  vxp.eta + ...
        - adginv(xj.g) * ady(xp.eta) * vxj.zeta + ...
        + vxj.eta;

% Variation of twist velocities
vetadot = adginv(xj.g) * vxp.etadot            - adginv(xj.g) * ady(xp.etadot)  * vxj.zeta + ...
        + adginv(xj.g) * ady(xj.eta) * vxp.eta - adginv(xj.g) * ady(ady(xj.eta) * xp.eta) * vxj.zeta + ...
        + vxj.etadot;



%% Make Output

% Stack state vector
vxc = [ ...
  vzeta ; ...
  veta ; ...
  vetadot ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
