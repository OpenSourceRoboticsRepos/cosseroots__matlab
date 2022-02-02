function varargout = reconstruction(rod, g0, qe, eta0, qedot, varargin)%#codegen
%% RECONSTRUCTION 
%
% [S, Y] = RECONSTRUCTION(ROD, G0, QE, ETA0, QEDOT)
%
% [S, Y] = RECONSTRUCTION(ROD, G0, QE, ETA0, QEDOT)
%
% [S, Y] = RECONSTRUCTION(___, Name, Value)
%
% SOL = RECONSTRUCTION(___)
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
% Outputs:
%
%   S                   Description of argument S
%
%   Y                   Description of argument Y
%
%   SOL                 Description of argument SOL
%
% See also:
%   COSSEROOTS.KINEMATICS.INTEGRAL.BACKWARD
%   COSSEROOTS.KINEMATICS.INTEGRAL.FORWARD



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-01
% Changelog:
%   2022-02-01
%       * Introduce function `ODEWRAPPER` to unify call to ODE functions taking
%       state vector X and parameter vector P but internally requiring the rod's
%       resolved kinematic properties
%       * Update H1 documentation
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%       * Replace `BOYER2021.TFORM2CART` by `TFORM2CART`
%   2022-01-24
%       * Update syntax to match object's of class `BOYER2021.BODY.ROD`
%   2022-01-20
%       * Initial release



%% Parse arguments

% RECONSTRUCTION(ROD, G0, QE, ETA0, QEDOT)
% RECONSTRUCTION(___, Name, Value)
narginchk(5, Inf);

% RECONSTRUCTION(___)
% SOL = RECONSTRUCTION(___)
% [T, Y] = RECONSTRUCTION(___)
% [T, Y, TE, YE, IE] = RECONSTRUCTION(___)
nargoutchk(0, 5);



%% Algorithm

% Parameter state
p = bundle(rod.MassMatrix, qe, qedot);

% Convert transformation of rode basis into rotation matrix and into position
[R0, r0] = tform2cart(g0);
Q0 = rotm2quat(R0);

% Initial state
x0 = [ ...
  Q0(:) ; ...
  r0(:) ; ...
  eta0(:) ; ...
];

% Span of integration
xspan = [ 0.0 , 1.0 ];

% Integrate
[varargout{1:nargout}] = ode45( ...
    @(s, x) odewrapper(@cosseroots.ode.reconstruction, rod, s, x, p) ...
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
