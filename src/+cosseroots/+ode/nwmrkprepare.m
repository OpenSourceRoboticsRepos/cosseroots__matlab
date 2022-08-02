function [u0, udot0, uddot0] = nwmrkprepare(xk, xe, options)%#codegen
%% NWMRKPREPARE Calculate the initial state for Newmark-Beta integration
%
% [U0, UDOT0, UDDOT0] = NWMRKPREPARE(XK, XE, OPTIONS) initializes initial values
% of Newmark-Beta integration scheme.
%
% Inputs:
%
%   XK
%
%   XE
% 
%   OPTIONS                 Options structure of parametrization of Newmark-Beta
%                         	integrator.
%
% Outputs:
%
%   U0                      (7+E)x1 vector of initial positions of Newmark-Beta
%                           integrator.
% 
%   UDOT0                   (6+E)x1 vector of intiial velocities of Newmark-Beta
%                           integrator.
% 
%   UDDOT0                  (6+E)x1 vector of intiial accelerations of
%                           Newmark-Beta integrator.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-05-02
% Changelog:
%   2022-05-02
%       * Update function signature to accept new COSSEROOTS.STATE structures
%       make function interface cleaner
%   2022-03-11
%       * Update H1 documentation
%       * Replace all occurences of `HTP*` with `TFORM*` to stay consistent with
%       MATLAB's robotics toolbox
%   2022-03-04
%       * Initial release



%% Parse arguments

% NWMRKPREPARE(XK, XE)
% NWMRKPREPARE(XK, XE, OPTIONS)
narginchk(2, 3);

% NWMRKPREPARE(___)
% U0 = NWMRKPREPARE(___)
% [U0, UDOT0] = NWMRKPREPARE(___)
% [U0, UDOT0, UDDOT0] = NWMRKPREPARE(___)
nargoutchk(0, 3);

% NWMRKPREPARE(XK, XE)
if nargin < 3 || isempty(options)
  options = struct();
end



%% Algorithm

% Initial positions
u0 = [ ...
  xk.g(:,1) ; ...
  xe.q(:,1) ; ...
];

% Initial velocities
udot0 = [ ...
  xk.eta(:,1) ; ...
  xe.qdot(:,1) ; ...
];

% Initial accelerations
uddot0 = [ ...
  xk.etadot(:,1) ; ...
  xe.qddot(:,1) ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
