function xc = forward(b, x, j)
%% FORWARD Forward kinematics of the RNEA to calculate child kinematic states
%
% XC = FORWARD(B, X, J) calculates the kinematic state XC of the body attached to
% joint J given its parent state XP and the joint transformation state XJ.
% 
% Inputs:
%
%   B                       Branch structure with fields
%                             Parent    1x1
%                             Child     1x1
%
%   X                       Kinematic state structure of parent body with fields
%                             g       7xN
%                             eta     6xN
%                             etadot  6xN
%
%   J                       Kinematic state structure of joint with fields
%                             g       7xN
%                             eta     6xN
%                             etadot  6xN
%
% Outputs:
%
%   Y                       Kinematic state of child body as
%                             Y = [ G ; ETA ; ETADOT ]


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

% FORWARD(B, X, J)
narginchk(3, 3);

% FORWARD(___)
% XC = FORWARD(___)
nargoutchk(0, 1);



%% Algorithm

% Position / transformation including relative tree transformation from parent
% to joint and from joint to child
g       = tformmult(x.g, j.g);

% Twists
eta     = permute( ...
            pagemult( ...
              adginv(j.g) ...
              , permute( ...
                x.eta ...
                , [1, 3, 2] ...
              ) ...
            ) ...
            , [1, 3, 2] ...
          ) + ...
          + j.eta;

% Twist velocities
etadot  = permute( ...
            pagemult( ...
              adginv(j.g) ...
              , permute(x.etadot, [1, 3, 2]) ...
            ) ...
            , [1, 3, 2] ...
          ) + ...
          + permute( ...
            pagemult( ...
              ady(eta) ...
              , permute( ...
                j.eta ...
                , [1, 3, 2] ...
              ) ...
            ) ...
            , [1, 3, 2] ...
          ) + ...
          + j.etadot;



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
