function varargout = backward(rod, g1, qe, eta1, qedot, eta1dot, qeddot, F1, options)%#codegen
%% BACKWARD 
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
%   ODE45 ODESET COSSEROOTS.KINEMATICS.INTEGRAL.FORWARD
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

% BACKWARD(ROD, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, F1)
% BACKWARD(ROD, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, F1, OPTIONS)
narginchk(8, 9);

% BACKWARD(___)
% SOL = BACKWARD(___)
% [T, Y] = BACKWARD(___)
% [T, Y, TE, YE, IE] = BACKWARD(___)
nargoutchk(0, 5);

% BACKWARD(ROD, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, F1)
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

% Quick variables
nqe = rod.NQe;

% Convert transformation of rode basis into rotation matrix and into position
[R1, r1] = tform2cart(g1);
Q1 = rotm2quat(R1);

% Initial state
x0 = [ ...
  Q1(:) ; ...           % 4   x 1 
  r1(:) ; ...           % 3   x 1
  eta1(:) ; ...         % 6   x 1
  eta1dot(:) ; ...      % 6   x 1
  F1(:) ; ...           % 6   x 1
  zeros(nqe, 1) ; ...   % nqe x 1
];

% Span of integration
xspan = [ 1.0 , 0.0 ];

% Setup ODE function for sensitivity ODE
if sensitvity
  % Push initial state of sensitivities into state vector
  x0 = [ x0 , eye(25 + nqe, 26) , zeros(25 + nqe, 3 * nqe) ];
  x0 = x0(:);
  
  odefun = @cosseroots.ode.backward_sensitivity;

% Setup ODE function for non-sensitivity ODE
else
  odefun = @cosseroots.ode.backward;
  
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
persistent cQ cr ceta cetadot cl cqa

if isempty(cQ)
  % Indices of where different partial Jacobians can be found in the Jacobian
  % state YJ
  cQ      = 0 +                 [1,2,3,4];
  cr      = 4 +                 [1,2,3];
  ceta    = 4 + 3 +             [1,2,3,4,5,6];
  cetadot = 4 + 3 + 6 +         [1,2,3,4,5,6];
  cl      = 4 + 3 + 6 + 6 +     [1,2,3,4,5,6];
  cqa     = 4 + 3 + 6 + 6 + 6 + 1;
  
end

% Quick variables
nqe = rod.NQe;

% Get elastic coordinates
[~, qe, qedot, qeddot] = unbundle(p, [6, 6], nqe, nqe, nqe);

% Evaluate strains
[xi, xidot, xiddot] = cosseroots.kinematics.strains(rod, s, qe, qedot, qeddot);

% Get configuration and Jacobian matrix (as vector) from state vector
[Q, r, eta, etadot, l, qa, jy, jp] = unbundle(x, 4, 3, 6, 6, 6, nqe, [25 + nqe, 26], [25 + nqe, 3 * nqe]);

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
  jl      = jy(:,cl);
  jqa     = jy(:,cqa);
  
  % Jacobian of solution with respect to parameters
  jqe     = jp(:,cqe);
  jqedot  = jp(:,cqedot);
  jqeddot = jp(:,cqeddot);
  
  % BACKWARD_SENSITIVITY(ROD, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, L, QA, JQ, JR, JETA, JETADOT, JL, JQA)
  dxds   = feval(odefun, rod, s, Q, r, xi, eta, xidot, etadot, xiddot, l, qa, jQ, jr, jqe, jeta, jqedot, jetadot, jqeddot, jl, jqa);
  
% Dispatch to ODE function without sensitivity
else
  %           BACKWARD(ROD, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, L, QA)
  dxds = feval(odefun, rod, s, Q, r, xi, eta, xidot, etadot, xiddot, l, qa);
  
end

% Turn matrix ODE into a vector ODE
dxds = dxds(:);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
