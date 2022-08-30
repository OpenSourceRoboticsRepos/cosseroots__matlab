function vxc = forward(b, x, j, vx, vj)
%% FORWARD Variation of forward kinematics of the RNEA to calculate child variation
%
% VXC = FORWARD(B, X, J, VX, VJ) calculates the variation of the kinematic state
% VXC of body C given its parent kinematic state X, its parent kinematic
% variation state VX, the joint kinematic state J, and the joint kinematic
% variation state VJ.
%
% Inputs:
%
%   B                       Branch structure with fields
%                             Parent    1x1
%                             Child     1x1
%
%   X                       Kinematic state structure of parent body with fields
%                             g       7x1
%                             eta     6x1
%                             etadot  6x1
%
%   J                       Kinematic state structure of joint with fields
%                             g       7x1
%                             eta     6x1
%                             etadot  6x1
%
%   VX                      Variation of kinematic state structure of parent
%                           body with fields
%                             zeta    6x1
%                             eta     6x1
%                             etadot  6x1
%
%   VJ                      Variation of kinematic state structure of joint with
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
% Date: 2022-08-30
% Changelog:
%   2022-08-30
%       * Add argument `B` of branch structure
%   2022-08-03
%       * Initial release



%% Parse arguments

% FORWARD(B, X, J, VX, VJ)
narginchk(5, 5);

% FORWARD(___)
% Y = FORWARD(___)
nargoutchk(0, 1);



%% Algorithm

% Variation of position
vzeta   = adginv(j.g) * vx.zeta + ...
          + vj.zeta;

% Variation of twists
veta = ady(adginv(j.g) * x.eta) * vj.zeta + ...
        + adginv(j.g) * vx.eta + ...
        + vj.eta;

% Variation of twist velocities
vetadot = ady(adginv(j.g) * x.etadot) * vj.zeta + adginv(j.g) * vx.etadot + ...
          - ady(j.eta) * veta + ady( adginv(j.g) * x.eta + j.eta ) * vj.eta + ...
          + vj.etadot;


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
