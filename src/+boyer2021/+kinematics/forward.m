function varargout = forward(rod, Q0, r0, q, eta0, qdot, eta0dot, qddot, F1, varargin)%#codegen
%% FORWARD 
%
% FORWARD(ROD, Q0, R0, Q, ETA0, QDOT, ETA0DOT, QDDOT)
%
% FORWARD(ROD, Q0, R0, Q, ETA0, QDOT, ETA0DOT, QDDOT, F1)
%
% FORWARD(___, Name, Value)
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   Q0                  Description of argument Q0
%
%   R0                  Description of argument R0
%
%   Q                   Description of argument Q
%
%   ETA0                Description of argument ETA0
%
%   QDOT                Description of argument QDOT
%
%   ETA0DOT             Description of argument ETA0DOT
%
%   QDDOT               Description of argument QDDOT
%
%   F1                  Description of argument F1
%
% Outputs:
%
%   SOL                 Description of argument SOL
%
% See also:
%   BOYER2021.KINEMATICS.BACKWARD BOYER2021.KINEMATICS.RECONSTRUCTION



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2021-11-30
% Changelog:
%   2021-11-30
%       * Update to new order of arguments
%   2021-11-12
%       * Add "fake" argument `F1` to have interface be same with
%       `BOYER2021.KINEMATICS.BACKWARD`
%   2021-11-05
%       * Move into package `boyer2021.kinematics`
%   2021-10-07
%       * Initial release



%% Parse arguments

% FORWARD(ROD, Q0, R0, Q, ETA0, QDOT, ETA0DOT, QDDOT)
% FORWARD(ROD, Q0, R0, Q, ETA0, QDOT, ETA0DOT, QDDOT, F1)
% FORWARD(___, Name, Value)
narginchk(8, Inf);

% FORWARD(___)
% SOL = FORWARD(___)
% [T, Y] = FORWARD(___)
% [T, Y, TE, YE, IE] = FORWARD(___)
nargoutchk(0, 5);

% FORWARD(ROD, Q0, R0, Q, ETA0, QDOT, ETA0DOT, QDDOT, [], Name, Value)
if nargin < 9 || isempty(F1)
  F1 = [];
end



%% Integrate

% Parameter state
p = bundle(rod.M, q, qdot, qddot);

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
    @(s, x) boyer2021.kinematics.forward_oderhs(rod, s, x, p) ...
  , xspan ...
  , x0 ...
  , odeset( ...
      'AbsTol', 1e-9 ...
    , 'RelTol', 1e-9 ...
    , varargin{:} ...
  ) ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
