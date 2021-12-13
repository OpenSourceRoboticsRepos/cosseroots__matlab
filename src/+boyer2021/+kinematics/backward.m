function varargout = backward(rod, g1, q, eta1, qdot, eta1dot, qddot, F1, varargin)%#codegen
%% BACKWARD 
%
% BACKWARD(ROD, G1, Q, ETA1, QDOT, ETA1DOT, QDDOT)
%
% BACKWARD(ROD, G1, Q, ETA1, QDOT, ETA1DOT, QDDOT, F1)
%
% BACKWARD(___, Name, Value)
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   G1                  Description of argument G1
%
%   Q                   Description of argument Q
%
%   ETA1                Description of argument ETA1
%
%   QDOT                Description of argument QDOT
%
%   ETA1DOT             Description of argument ETA1DOT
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
%   BOYER2021.KINEMATICS.FORWARD BOYER2021.KINEMATICS.RECONSTRUCTION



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
%       * Add default value for `F1`
%   2021-11-05
%       * Move into package `boyer2021.kinematics`
%   2021-10-07
%       * Initial release



%% Parse arguments

% BACKWARD(ROD, G1, Q, ETA1, QDOT, ETA1DOT, QDDOT)
% BACKWARD(ROD, G1, Q, ETA1, QDOT, ETA1DOT, QDDOT, F1)
% BACKWARD(___, Name, Value)
narginchk(7, Inf);

% BACKWARD(___)
% SOL = BACKWARD(___)
% [T, Y] = BACKWARD(___)
% [T, Y, TE, YE, IE] = BACKWARD(___)
nargoutchk(0, 5);

if nargin < 8 || isempty(F1)
  F1 = [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ];
end



%% Algorithm

% Split distal configuration into rotation and position
Q1 = unbundle(g1, 4);

% Parameter state
p = bundle(rod.M, q, qdot, qddot);

% Transformation from global to body coordinates
Ad = boyer2021.adginv( ...
  [ 0.0 ; 0.0 ; 0.0 ] ...
  , quat2rotm(Q1) ...
);

% Initial state
x0 = [ ...
  g1 ; ...
  eta1 ; ...
  eta1dot ; ...
  Ad * F1 ; ...
  zeros(numel(q), 1) ; ...
];

% Span of integration
xspan = [ 1.0 , 0.0 ];

% Integrate
[varargout{1:max(1, nargout)}] = ode45( ...
    @(s, x) boyer2021.kinematics.backward_oderhs(rod, s, x, p) ...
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
