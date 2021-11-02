function varargout = forward(rod, Q0, r0, eta0, eta0dot, q, qdot, qddot, varargin)
%% FORWARD 
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   Q0                  Description of argument Q0
%
%   R0                  Description of argument R0
%
%   ETA0                Description of argument ETA0
%
%   ETA0DOT             Description of argument ETA0DOT
%
%   Q                   Description of argument Q
%
%   QDOT                Description of argument QDOT
%
%   QDDOT               Description of argument QDDOT
%
% Outputs:
%
%   SOL                 Description of argument SOL



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2021-10-07
% Changelog:
%   2021-10-07
%       * Initial release



%% Do your code magic here

% Parameter state
p = boyer2021.pack_p(rod, q, qdot, qddot);

% Initial state
x0 = [ ...
  Q0 ; ...
  r0 ; ...
  eta0 ; ...
  eta0dot ; ...
];

% Span of integration
xspan = [ 0.0 , 1.0 ];

% Integrate
[varargout{1:max(1, nargout)}] = ode45( ...
    @(s, x) boyer2021.forward_oderhs(rod, s, x, p) ...
  , xspan ...
  , x0 ...
  , varargin{:} ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
