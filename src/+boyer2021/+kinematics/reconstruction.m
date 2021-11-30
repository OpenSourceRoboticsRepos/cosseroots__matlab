function varargout = reconstruction(rod, Q0, r0, q, eta0, qdot, varargin)%#codegen
%% RECONSTRUCTION 
%
% RECONSTRUCTION(ROD, Q0, R0, Q, ETA0, QDOT)
%
% RECONSTRUCTION(___, Name, Value)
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
% Outputs:
%
%   SOL                 Description of argument SOL
%
% See also:
%   BOYER2021.KINEMATICS.BACKWARD BOYER2021.KINEMATICS.FORWARD



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2021-11-30
% Changelog:
%   2021-11-30
%       * Update to new order of arguments
%   2021-11-05
%       * Move into package `boyer2021.kinematics`
%   2021-10-07
%       * Initial release



%% Parse arguments

% RECONSTRUCTION(ROD, Q0, R0, Q, ETA0, QDOT)
% RECONSTRUCTION(___, Name, Value)
narginchk(6, Inf);

% RECONSTRUCTION(___)
% SOL = RECONSTRUCTION(___)
% [T, Y] = RECONSTRUCTION(___)
% [T, Y, TE, YE, IE] = RECONSTRUCTION(___)
nargoutchk(0, 5);



%% Integrate

% Parameter state
p = bundle(rod.M, q, qdot);

% Initial state
x0 = [ ...
  Q0 ; ...
  r0 ; ...
  eta0 ; ...
];

% Span of integration
xspan = [ 0.0 , 1.0 ];

% Integrate
[varargout{1:max(1, nargout)}] = ode45( ...
    @(s, x) boyer2021.kinematics.reconstruction_oderhs(rod, s, x, p) ...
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
