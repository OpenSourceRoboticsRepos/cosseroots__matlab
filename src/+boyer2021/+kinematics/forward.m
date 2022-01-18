function varargout = forward(rod, g0, qe, eta0, qedot, eta0dot, qeddot, F0, solver, varargin)%#codegen
%% FORWARD 
%
% FORWARD(ROD, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT)
%
% FORWARD(ROD, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F0)
%
% FORWARD(ROD, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F0, SOLVER)
%
% FORWARD(___, Name, Value)
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   G0                  Description of argument G0
%
%   QE                  Description of argument QE
%
%   ETA0                Description of argument ETA0
%
%   QEDOT               Description of argument QEDOT
%
%   ETA0DOT             Description of argument ETA0DOT
%
%   QEDDOT              Description of argument QEDDOT
%
%   F0                  Force on bar at S = 0 in local frame.
%
%   SOLVER              Name of solver for reconstruction kinematics. Either
%                       `INTEGRAL` or `SPECTRAL`.
%
% Outputs:
%
%   SOL                 Description of argument SOL
%
% See also:
%   BOYER2021.KINEMATICS.BACKWARD BOYER2021.KINEMATICS.RECONSTRUCTION



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-01-18
% Changelog:
%   2022-01-18
%       * Add support for spectral integration of reconstruction ODE
%   2022-01-18
%       * Rename argument `F1` to `F0` to correctly match model variable name
%   2021-12-14
%       * Rename variables of generalized strains to `QE`, `QEDOT`, `QEDDOT`
%       respectively to reduce ambiguity of variable with conventional
%       generalized coordinates Q or with a quaternion Q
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

% FORWARD(ROD, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT)
% FORWARD(ROD, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F0)
% FORWARD(___, Name, Value)
narginchk(7, Inf);

% FORWARD(___)
% SOL = FORWARD(___)
% [T, Y] = FORWARD(___)
% [T, Y, TE, YE, IE] = FORWARD(___)
nargoutchk(0, 5);

% FORWARD(ROD, GO, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, [])
% FORWARD(ROD, GO, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, [], ...)
if nargin < 8 || isempty(F0)
  F0 = [];
end

% FORWARD(ROD, GO, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F0, [])
% FORWARD(ROD, GO, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F0, [], Name, Value, ...)
if nargin < 9 || isempty(solver)
  solver = 'integral';
end



%% Algorithm

% Evaluate proximal force
F0 = boyer2021.forces.external(rod, 0.00, g0, eta0);

% Parameter state
p = bundle(rod.M, qe, qedot, qeddot);

% Convert transformation of rode basis into rotation matrix and into position
[R0, r0] = boyer2021.tform2cart(g0);
Q0 = rotm2quat(R0);

% Initial state
x0 = [ ...
  Q0(:) ; ...
  r0(:) ; ...
  eta0(:) ; ...
  eta0dot(:) ; ...
];

switch lower(solver)
  case 'spectral'
    [varargout{1:nargout}] = boyer2021.kinematics.forward_spectral(rod, p, x0, varargin{:});
    
  otherwise
    % Span of integration
    xspan = [ 0.0 , 1.0 ];

    % Integrate
    [varargout{1:nargout}] = ode45( ...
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


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
