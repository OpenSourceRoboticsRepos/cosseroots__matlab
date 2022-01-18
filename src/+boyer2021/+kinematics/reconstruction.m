function varargout = reconstruction(rod, g0, qe, eta0, qedot, solver, varargin)%#codegen
%% RECONSTRUCTION 
%
% RECONSTRUCTION(ROD, G0, QE, ETA0, QEDOT)
%
% RECONSTRUCTION(ROD, G0, QE, ETA0, QEDOT, SOLVER)
%
% RECONSTRUCTION(___, Name, Value)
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
%   SOLVER              Name of solver for reconstruction kinematics. Either
%                       `INTEGRAL` or `SPECTRAL`.
%
% Outputs:
%
%   SOL                 Description of argument SOL
%
% See also:
%   BOYER2021.KINEMATICS.BACKWARD BOYER2021.KINEMATICS.FORWARD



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
%   2021-11-30
%       * Update to new order of arguments
%       * Update to common syntax and replace tuple `(Q0, R0)` with `G0`
%   2021-11-05
%       * Move into package `boyer2021.kinematics`
%   2021-10-07
%       * Initial release



%% Parse arguments

% RECONSTRUCTION(ROD, G0, QE, ETA0, QEDOT)
% RECONSTRUCTION(ROD, G0, QE, ETA0, QEDOT, SOLVER)
% RECONSTRUCTION(___, Name, Value)
narginchk(5, Inf);

% RECONSTRUCTION(___)
% SOL = RECONSTRUCTION(___)
% [T, Y] = RECONSTRUCTION(___)
% [T, Y, TE, YE, IE] = RECONSTRUCTION(___)
nargoutchk(0, 5);

% RECONSTRUCTION(ROD, G0, QE, ETA0, QEDOT)
% RECONSTRUCTION(ROD, G0, QE, ETA0, QEDOT, [], Name, Value, ...)
if nargin < 6 || isempty(solver)
  solver = 'integral';
end



%% Algorithm

% Parameter state
p = bundle(rod.M, qe, qedot);

% Convert transformation of rode basis into rotation matrix and into position
[R0, r0] = boyer2021.tform2cart(g0);
Q0 = rotm2quat(R0);

% Initial state
x0 = [ ...
  Q0(:) ; ...
  r0(:) ; ...
  eta0(:) ; ...
];

switch lower(solver)
  case 'spectral'
    [varargout{1:nargout}] = boyer2021.kinematics.reconstruction_spectral(rod, p, x0, varargin{:});
    
  otherwise
    % Span of integration
    xspan = [ 0.0 , 1.0 ];

    % Integrate
    [varargout{1:nargout}] = ode45( ...
        @(s, x) boyer2021.kinematics.reconstruction_oderhs(rod, s, x, p) ...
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
