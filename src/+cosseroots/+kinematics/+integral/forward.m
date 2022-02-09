function varargout = forward(rod, g0, qe, eta0, qedot, eta0dot, qeddot, F0, options)%#codegen
%% FORWARD 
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
%   ODE45 ODESET COSSEROOTS.KINEMATICS.INTEGRAL.BACKWARD
%   COSSEROOTS.KINEMATICS.INTEGRAL.RECONSTRUCTION



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-09
% Changelog:
%   2022-02-09
%       * Add support for Jacobian with respect to elastic coordinates
%   2022-02-03
%       * Mark all arguments required as this is the lowest-level function of
%       the kinematics model. The caller must know what they're doing.
%       * Fix H1 documentation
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

% FORWARD(ROD, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F0)
% FORWARD(ROD, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F0, OPTIONS)
narginchk(8, 9);

% FORWARD(___)
% SOL = FORWARD(___)
% [T, Y] = FORWARD(___)
% [T, Y, TE, YE, IE] = FORWARD(___)
nargoutchk(0, 5);

% FORWARD(ROD, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F0)
if nargin < 9 || isempty(options)
  options = struct();
end



%% Algorithm

% Default options to ODE solver
defaultopt = struct( ...
    'AbsTol', 1e-6 ...
  , 'RelTol', 1e-6 ...
);
[options, sensitvity] = odearguments(defaultopt, options);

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

% Setup ODE function for sensitivity ODE
if sensitvity
  % Push initial state of sensitivities into state vector
  x0 = [ x0 , eye(19, 19), zeros(19, 3 * rod.NQe) ];
  x0 = x0(:);
  
  odefun = @cosseroots.ode.forward_sensitivity;

% Setup ODE function for non-sensitivity ODE
else
  odefun = @cosseroots.ode.forward;
  
end

% Integrate
[varargout{1:nargout}] = ode45( ...
    @(s, x) odewrapper(odefun, rod, s, x, p, sensitvity) ...
  , xspan ...
  , x0 ...
  , odeset(options) ...
);


end


function dxds = odewrapper(odefun, rod, s, x, p, sensitivity)
%% ODEWRAPPER



% Persistent variables that don't change for multiple calls to this function
persistent cQ cr ceta cetadot

if isempty(cQ)
  % Indices of where different partial Jacobians can be found in the Jacobian
  % state YJ
  cQ      = 0         + [1,2,3,4];
  cr      = cQ(end)   + [1,2,3];
  ceta    = cr(end)   + [1,2,3,4,5,6];
  cetadot = ceta(end) + [1,2,3,4,5,6];
  
end

% Quick variables
nqe = rod.NQe;

% Get elastic coordinates
[~, qe, qedot, qeddot] = unbundle(p, [6, 6], nqe, nqe, nqe);

% Evaluate strains
[xi, xidot, xiddot] = cosseroots.kinematics.strains(rod, s, qe, qedot, qeddot);

% Get configuration and Jacobian matrix (as vector) from state vector
[Q, r, eta, etadot, jy, jp] = unbundle(x, 4, 3, 6, 6, [19, 19], [19, 3 * nqe]);

% Dispatch to ODE function including sensitivity matrices
if sensitivity
  % Column indices for Jacobians of solution wrt elastic coordinates
  cqe     = 0 * nqe + (1:nqe);
  cqedot  = 1 * nqe + (1:nqe);
  cqeddot = 2 * nqe + (1:nqe);
  
  % Jacobian of solution with respect to state
  jQ      = jy(:,cQ);
  jr      = jy(:,cr);
  jeta    = jy(:,ceta);
  jetadot = jy(:,cetadot);
  
  % Jacobian of solution with respect to parameters
  jqe     = jp(:,cqe);
  jqedot  = jp(:,cqedot);
  jqeddot = jp(:,cqeddot);
  
  % FORWARD_SENSITIVITY(ROD, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, JQ, JR, JETA, JETADOT)
  dxds  = feval(odefun, rod, s, Q, r, xi, eta, xidot, etadot, xiddot, jQ, jr, jqe, jeta, jqedot, jqeddot, jetadot);
  
% Dispatch to ODE function without sensitivity
else
  %            FORWARD(ROD, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT)
  dxds = feval(odefun, rod, s, Q, r, xi, eta, xidot, etadot, xiddot);
  
end

% Turn matrix ODE into a vector ODE
dxds = dxds(:);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
