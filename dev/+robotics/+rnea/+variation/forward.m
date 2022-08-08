function vxc = forward(x, j, vx, vj)
%% FORWARD Variation of forward kinematics of the RNEA to calculate child variation
%
% VXC = FORWARD(X, J, VX, VJ) calculates the variation of the kinematic
% state VXC of body C given its parent kinematic state X, its parent kinematic
% variation state VX, the joint kinematic state J, and the joint kinematic
% variation state VJ.
%
% Inputs:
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
% Date: 2022-08-03
% Changelog:
%   2022-08-03
%       * Initial release



%% Parse arguments

% FORWARD(X, J, VX, VJ)
narginchk(4, 4);

% FORWARD(___)
% Y = FORWARD(___)
nargoutchk(0, 1);



%% Algorithm

% Variation of position
vzeta   = adginv(j.g) * vx.zeta + ...
        + vj.zeta;

% Variation of twists
veta    = adginv(j.g)              * vx.eta + ...
        - adginv(j.g) * ady(x.eta) * vj.zeta + ...
        + vj.eta;

% Variation of twist velocities
vetadot = adginv(j.g) * vx.etadot           - adginv(j.g) * ady(x.etadot)  * vj.zeta + ...
        + adginv(j.g) * ady(j.eta) * vx.eta - adginv(j.g) * ady(ady(j.eta) * x.eta) * vj.zeta + ...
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
