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

% Homogenous parameters of transformations
g_p = state2pos(kp);
g_j = state2pos(kj);

% Twists of transformations
eta_p = state2vel(kp);
eta_j = state2vel(kj);

% Twist velocities of transformations
etadot_p = state2acc(kp);
etadot_j = state2acc(kj);

% Position / transformation including relative tree transformation from parent
% to joint and from joint to child
g       = tparmul(g_p, g_j);

% Twists
eta     = permute( ...
            pagemult( ...
              adginv(g_j) ...
              , permute( ...
                eta_p ...
                , [1, 3, 2] ...
              ) ...
            ) ...
            , [1, 3, 2] ...
          ) + ...
          + eta_j;

% Twist velocities
etadot  = permute( ...
            pagemult( ...
              adginv(g_j) ...
              , permute(etadot_p, [1, 3, 2]) ...
            ) ...
            , [1, 3, 2] ...
          ) + ...
          ... % ad(eta) * eta_J
          + permute( ...
            pagemult( ...
              ady(eta) ...
              , permute( ...
                eta_j ...
                , [1, 3, 2] ...
              ) ...
            ) ...
            , [1, 3, 2] ...
          ) + ...
          + etadot_j;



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
