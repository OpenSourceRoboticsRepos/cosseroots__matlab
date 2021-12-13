function varargout = forward(rod, g0, q, eta0, qdot, eta0dot, qddot, F1, varargin)%#codegen
%% FORWARD 
%
% FORWARD(ROD, G0, Q, ETA0, QDOT, ETA0DOT, QDDOT)
%
% FORWARD(ROD, G0, Q, ETA0, QDOT, ETA0DOT, QDDOT, F1)
%
% FORWARD(___, Name, Value)
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   G0                  Description of argument G0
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
% Date: 2021-12-13
% Changelog:
%   2021-12-13
%       * Change default values of `AbsTol` and `RelTol` to 1e-6
%   2021-11-30
%       * Update to new order of arguments
%       * Update to common syntax and replace tuple `(Q0, R0)` with `G0`
%   2021-11-12
%       * Add "fake" argument `F1` to have interface be same with
%       `BOYER2021.KINEMATICS.BACKWARD`
%   2021-11-05
%       * Move into package `boyer2021.kinematics`
%   2021-10-07
%       * Initial release



%% Parse arguments

% FORWARD(ROD, G0, Q, ETA0, QDOT, ETA0DOT, QDDOT)
% FORWARD(ROD, G0, Q, ETA0, QDOT, ETA0DOT, QDDOT, F1)
% FORWARD(___, Name, Value)
narginchk(7, Inf);

% FORWARD(___)
% SOL = FORWARD(___)
% [T, Y] = FORWARD(___)
% [T, Y, TE, YE, IE] = FORWARD(___)
nargoutchk(0, 5);

% FORWARD(ROD, GO, Q, ETA0, QDOT, ETA0DOT, QDDOT, [], Name, Value)
if nargin < 8 || isempty(F1)
  F1 = [];
end



%% Algorithm

% Parameter state
p = bundle(rod.M, q, qdot, qddot);

% Initial state
x0 = [ ...
  g0 ; ...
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
      'AbsTol', 1e-6 ...
    , 'RelTol', 1e-6 ...
    , varargin{:} ...
  ) ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
