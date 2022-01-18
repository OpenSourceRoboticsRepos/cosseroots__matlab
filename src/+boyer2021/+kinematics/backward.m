function varargout = backward(rod, g1, qe, eta1, qedot, eta1dot, qeddot, F1, solver, varargin)%#codegen
%% BACKWARD 
%
% BACKWARD(ROD, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT)
%
% BACKWARD(ROD, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, F1)
%
% BACKWARD(ROD, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, F1, SOLVER)
%
% BACKWARD(___, Name, Value)
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   G1                  Description of argument G1
%
%   QE                  Description of argument QE
%
%   ETA1                Description of argument ETA1
%
%   QEDOT               Description of argument QEDOT
%
%   ETA1DOT             Description of argument ETA1DOT
%
%   QEDDOT              Description of argument QEDDOT
%
%   F1                  Force on bar at S = L in local frame.
%
%   SOLVER              Name of solver for reconstruction kinematics. Either
%                       `INTEGRAL` or `SPECTRAL`.
%
% Outputs:
%
%   SOL                 Description of argument SOL
%
% See also:
%   BOYER2021.KINEMATICS.FORWARD BOYER2021.KINEMATICS.RECONSTRUCTION



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-01-18
% Changelog:
%   2022-01-18
%       * Add support for spectral integration of reconstruction ODE
%   2021-12-14
%       * Rename variables of generalized strains to `QE`, `QEDOT`, `QEDDOT`
%       respectively to reduce ambiguity of variable with conventional
%       generalized coordinates Q or with a quaternion Q
%   2021-12-13
%       * Change default values of `AbsTol` and `RelTol` to 1e-6
%       * Ensure F1 is a local force in the algorithm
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

% BACKWARD(ROD, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT)
% BACKWARD(ROD, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, F1)
% BACKWARD(___, Name, Value)
narginchk(7, Inf);

% BACKWARD(___)
% SOL = BACKWARD(___)
% [T, Y] = BACKWARD(___)
% [T, Y, TE, YE, IE] = BACKWARD(___)
nargoutchk(0, 5);

% BACKWARD(ROD, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT)
% BACKWARD(ROD, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, [], ...)
if nargin < 8 || isempty(F1)
  F1 = [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ];
end

% BACKWARD(ROD, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, F1)
% BACKWARD(ROD, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, F1, [], Name, Value, ...)
if nargin < 9 || isempty(solver)
  solver = 'integral';
end



%% Algorithm

% Evaluate distal force
F1 = boyer2021.forces.external(rod, 1.00, g1, eta1);

% Parameter state
p = bundle(rod.M, qe, qedot, qeddot);

% Convert transformation of rode basis into rotation matrix and into position
[R1, r1] = boyer2021.tform2cart(g1);
Q1 = rotm2quat(R1);

% Initial state
x0 = [ ...
  Q1(:) ; ...
  r1(:) ; ...
  eta1(:) ; ...
  eta1dot(:) ; ...
  F1(:) ; ...
  zeros(rod.NQe, 1) ; ...
];

switch lower(solver)
  case 'spectral'
    [varargout{1:nargout}] = boyer2021.kinematics.backward_spectral(rod, p, x0, varargin{:});
    
  otherwise
    % Span of integration
    xspan = [ 1.0 , 0.0 ];

    % Integrate
    [varargout{1:nargout}] = ode45( ...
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


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
