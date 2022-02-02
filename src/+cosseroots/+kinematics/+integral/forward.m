function varargout = forward(rod, g0, qe, eta0, qedot, eta0dot, qeddot, F0, options)%#codegen
%% FORWARD 
%
% [S, Y] = FORWARD(ROD, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT)
%
% [S, Y] = FORWARD(ROD, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F0)
%
% [S, Y] = FORWARD(ROD, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F0, OPTIONS)
%
% SOL = FORWARD(___)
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
%   F0                  Force on rod at S = 0 in local frame.
%
%   OPTIONS             Options structure for the underlying kinematics solver
%                       algorithm. In case of an `INTEGRAL` solver, the options
%                       structure must be valid ODE solver options. In case of a
%                       `SPECTRAL` solver, the options structure must match the
%                       options provided by ODESPEC.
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
%   COSSEROOTS.KINEMATICS.INTEGRAL.RECONSTRUCTION ODE45 ODESET



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-02
% Changelog:
%   2022-02-02
%       * Replace argument `VARARGIN` by `OPTIONS` structure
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

% FORWARD(ROD, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT)
% FORWARD(ROD, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F0)
% FORWARD(ROD, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F0, OPTIONS)
narginchk(7, Inf);

% FORWARD(___)
% SOL = FORWARD(___)
% [T, Y] = FORWARD(___)
% [T, Y, TE, YE, IE] = FORWARD(___)
nargoutchk(0, 5);

% FORWARD(ROD, GO, QE, ETA0, QEDOT, ETA0DOT, QEDDOT)
% FORWARD(ROD, GO, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, [])
% FORWARD(ROD, GO, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, [], OPTIONS)
if nargin < 8 || isempty(F0)
  F0 = [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ];
end

% FORWARD(ROD, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F0)
if nargin < 9 || isempty(options)
  options = struct();
end



%% Algorithm

% Parameter state
p = bundle(rod.MassMatrix, qe, qedot, qeddot);

% Convert transformation of rode basis into rotation matrix and into position
[R0, r0] = tform2cart(g0);
Q0 = rotm2quat(R0);

% Initial state
x0 = [ ...
  Q0(:) ; ...
  r0(:) ; ...
  eta0(:) ; ...
  eta0dot(:) ; ...
];

% Span of integration
xspan = [ 0.0 , 1.0 ];

% Default options to ODE solver
defaultopt = struct( ...
    'AbsTol', 1e-6 ...
  , 'RelTol', 1e-6 ...
);

% Integrate
[varargout{1:nargout}] = ode45( ...
    @(s, x) odewrapper(@cosseroots.ode.forward, rod, s, x, p) ...
  , xspan ...
  , x0 ...
  , odeset(defaultopt, options) ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
