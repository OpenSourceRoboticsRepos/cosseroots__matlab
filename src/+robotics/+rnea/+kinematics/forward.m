function k = forward(b, kp, kj)
%% FORWARD Forward kinematics of the RNEA to calculate child kinematic states
%
% K = FORWARD(B, KP, J) calculates the kinematic state K of joint J's right side
% given its parent state KP and the joint transformation state J.
% 
% Inputs:
%
%   B                       Branch structure with fields
%                             Parent    1x1
%                             Child     1x1
%
%   KP                      Kinematic state structure of parent body with fields
%                             g       7xN
%                             eta     6xN
%                             etadot  6xN
%
%   KJ                      Kinematic state structure of joint with fields
%                             g       7xN
%                             eta     6xN
%                             etadot  6xN
%
% Outputs:
%
%   K                       Kinematic state of joint's right side
%                             K = [ G ; ETA ; ETADOT ]


%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-26
% Changelog:
%   2022-08-26
%       * Add input argument `B` representing the branch structure
%   2022-08-22
%       * Add support for arrays of states i.e., values over time
%   2022-08-03
%       * Initial release



%% Parse arguments

% FORWARD(B, XP, KJ)
narginchk(3, 3);

% FORWARD(___)
% K = FORWARD(___)
nargoutchk(0, 1);



%% Algorithm

% Position / transformation including relative tree transformation from parent
% to joint and from joint to child
g       = tformmult(k2tform(kp), k2tform(kj));

% Twists
eta     = permute( ...
            pagemult( ...
              adginv(k2tform(kj)) ...
              , permute( ...
                k2eta(kp) ...
                , [1, 3, 2] ...
              ) ...
            ) ...
            , [1, 3, 2] ...
          ) + ...
          + k2eta(kj);

% Twist velocities
etadot  = permute( ...
            pagemult( ...
              adginv(k2tform(kj)) ...
              , permute(k2etadot(kp), [1, 3, 2]) ...
            ) ...
            , [1, 3, 2] ...
          ) + ...
          + permute( ...
            pagemult( ...
              ady(eta) ...
              , permute( ...
                k2eta(kj) ...
                , [1, 3, 2] ...
              ) ...
            ) ...
            , [1, 3, 2] ...
          ) + ...
          + k2etadot(kj);



%% Make Output

% Stack state vector
k = [ ...
  g ; ...
  eta ; ...
  etadot ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
