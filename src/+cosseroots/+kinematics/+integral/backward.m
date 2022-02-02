function varargout = backward(rod, g1, qe, eta1, qedot, eta1dot, qeddot, F1, options)%#codegen
%% BACKWARD 
%
% [S, Y] = BACKWARD(ROD, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT)
%
% [S, Y] = BACKWARD(ROD, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, F1)
%
% [S, Y] = BACKWARD(ROD, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, F1, OPTIONS)
%
% SOL = BACKWARD(___)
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
%   F1                  Force on rod at S = 1 in local frame.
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
%   COSSEROOTS.KINEMATICS.INTEGRAL.FORWARD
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

% BACKWARD(ROD, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT)
% BACKWARD(ROD, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, F1)
% BACKWARD(ROD, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, F1, OPTIONS)
narginchk(7, 9);

% BACKWARD(___)
% SOL = BACKWARD(___)
% [T, Y] = BACKWARD(___)
% [T, Y, TE, YE, IE] = BACKWARD(___)
nargoutchk(0, 5);

% BACKWARD(ROD, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT)
% BACKWARD(ROD, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, [])
% BACKWARD(ROD, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, [], OPTIONS)
if nargin < 8 || isempty(F1)
  F1 = [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ];
end

% BACKWARD(ROD, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, F1)
if nargin < 9 || isempty(options)
  options = struct();
end



%% Algorithm

% Parameter state
p = bundle(rod.MassMatrix, qe, qedot, qeddot);

% Convert transformation of rode basis into rotation matrix and into position
[R1, r1] = tform2cart(g1);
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

% Span of integration
xspan = [ 1.0 , 0.0 ];

% Default options to ODE solver
defaultopt = struct( ...
    'AbsTol', 1e-6 ...
  , 'RelTol', 1e-6 ...
);

% Integrate
[varargout{1:nargout}] = ode45( ...
    @(s, x) odewrapper(@cosseroots.ode.backward, rod, s, x, p) ...
  , xspan ...
  , x0 ...
  , odeset(defaultopt, options) ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
