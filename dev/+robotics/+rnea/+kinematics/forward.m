function xc = forward(xp, xj)
%% FORWARD Forward kinematics of the RNEA to calculate child kinematic states
%
% XC = FORWARD(XP, XJ) calculates the kinematic state XC of the body attached to
% joint J given its parent state XP and the joint transformation state XJ.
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
% Outputs:
%
%   Y                       Kinematic state of child body as
%                             Y = [ G ; ETA ; ETADOT ]


%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-03
% Changelog:
%   2022-08-03
%       * Initial release



%% Parse arguments

% FORWARD(XKP, XJ)
narginchk(2, 2);

% FORWARD(___)
% XC = FORWARD(___)
nargoutchk(0, 1);



%% Algorithm

% Position / transformation
g       = tmat2tform(tform2tmat(xp.g) * tform2tmat(xj.g));

% Twists
eta     = adginv(xj.g) * xp.eta + ...
        + xj.eta;

% Twist velocities
etadot  = adginv(xj.g) * (  xp.etadot + ady(xj.eta) * xp.eta) + ...
        + xj.etadot;



%% Make Output

% Stack state vector
xc = [ ...
  g ; ...
  eta ; ...
  etadot ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
