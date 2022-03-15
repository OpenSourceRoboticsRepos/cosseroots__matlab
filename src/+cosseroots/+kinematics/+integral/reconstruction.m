function varargout = reconstruction(rod, t, g0, qe, eta0, qedot, options)%#codegen
%% RECONSTRUCTION 
%
% [S, Y] = RECONSTRUCTION(ROD, T, G0, QE, ETA0, QEDOT)
%
% [S, Y] = RECONSTRUCTION(ROD, T, G0, QE, ETA0, QEDOT, OPTIONS)
%
% SOL = RECONSTRUCTION(___)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate reconstruction
%                           kinematics.
%
%   G0                      7x1 homogeneous transformations of configuration of
%                           proximal cross section.
%
%   QE                      Ex1 vector of elastic positions.
%
%   ETA0                    6x1 vector of proximal twists.
%
%   QEDOT                   Ex1 vector of elastic velocities.
%
%   OPTIONS                 Options structure compatible with `ODEXY`.
%
% Outputs:
%
%   S                       Nx1 array of path coordinates.
%
%   Y                       Nx13 array of rod's state.
%
%   SOL                     Solution structure that can be used with DEVAL to
%                           evaluate the state at intermediate points on the
%                           integrating interval.
%
% See also:
%   ODE45 ODESET COSSEROOTS.KINEMATICS.INTEGRAL.BACKWARD
%   COSSEROOTS.KINEMATICS.INTEGRAL.FORWARD



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-15
% Changelog:
%   2022-03-15
%       * Update to respect new location of sensitivity ODE
%   2022-03-14
%       * Add argument `T`
%   2022-03-11
%       * Update H1 documentation: fix help for dimensions of inputs/outputs
%       * Update H1 documentation
%       * Replace all occurences of `HTP*` with `TFORM*` to stay consistent with
%       MATLAB's robotics toolbox
%   2022-03-04
%       * Replace uses of `FEVAL` with calling directly the function handle
%   2022-03-01
%       * Update H1 documentation
%   2022-02-15
%       * Renaming of internal variables
%   2022-02-14
%       * Replace homogeneous transformation matrices by their parameter vector.
%       This now makes use of `htp*` instead of `tform*` functions
%       * Remove normalization of quaternions
%   2022-02-10
%       * Unify code and outsorce splitting of solution Jacobians into `SPLITJY`
%       and `SPLITJP`
%   2022-02-09
%       * Add support for Jacobian with respect to elastic coordinates
%   2022-02-03
%       * Fix H1 documentation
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

% RECONSTRUCTION(ROD, T, G0, QE, ETA0, QEDOT)
% RECONSTRUCTION(ROD, T, G0, QE, ETA0, QEDOT, OPTIONS)
narginchk(6, 7);

% RECONSTRUCTION(___)
% SOL = RECONSTRUCTION(___)
% [T, Y] = RECONSTRUCTION(___)
nargoutchk(0, 2);

% RECONSTRUCTION(ROD, T, G0, QE, ETA0, QEDOT)
if nargin < 7 || isempty(options)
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
p = bundle(rod.MassMatrix, qe, qedot);

% Convert transformation of rod basis into rotation matrix and into position
Q0 = tform2quat(g0);
R0 = tform2rotm(g0);
r0 = tform2trans(g0);

% Initial state
x0 = [ ...
  Q0(:) ; ...
  r0(:) ; ...
  eta0(:) ; ...
];

% Span of integration
xspan = [ 0.0 , 1.0 ];

% Setup ODE function for sensitivity ODE
if sensitvity
  % Push initial state of sensitivities into state vector
  x0 = [ x0 , eye(13, 13) , zeros(13, 2 * rod.NQe)];
  x0 = x0(:);
  
  odefun = @cosseroots.ode.sensitivity.reconstruction;

% Setup ODE function for non-sensitivity ODE
else
  odefun = @cosseroots.ode.reconstruction;
  
end

% Integrate
[varargout{1:nargout}] = ode45( ...
    @(s, x) odewrapper(odefun, rod, t, s, x, p, sensitvity) ...
  , xspan ...
  , x0 ...
  , odeset(options) ...
);


end


function dxds = odewrapper(odefun, rod, t, s, x, p, sensitivity)
%% ODEWRAPPER



% Persistent variables that don't change for multiple calls to this function
persistent etadot

% "Fake" twist accelerations for reconstruction
if isempty(etadot)
  etadot  = zeros(6, 1);
end

% Quick variables
nqe = rod.NQe;

% Get elastic coordinates
[~, qe, qedot, qeddot] = unbundle(p, [6, 6], nqe, nqe, nqe);

% Evaluate strains
[xi, xidot, xiddot] = cosseroots.kinematics.strains(rod, s, qe, qedot, qeddot);

% Get configuration and Jacobian matrix (as vector) from state vector
[Q, r, eta, dy_dy0, dy_dp] = unbundle(x, 4, 3, 6, [13, 13], [13, 2 * nqe]);

% Populate non-existing accelerations
jqeddot = zeros(19, nqe);

% Dispatch to ODE function including sensitivity matrices
if sensitivity
  % Split padded solution Jacobian into its sub-Jacobians
  [jQ, jr, jeta, jetadot] = splitjy0(blkdiag(dy_dy0, zeros(6, 6)));
  
  % Split padded parameter Jacobian into its sub-Jacobians
  [jqe, jqedot] = splitjp([ dy_dp ; zeros(6, 2 * nqe)], nqe);
  
  % SENSITIVITY.RECONSTRUCTION(ROD, T, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, JQ, JR, JQE, JETA, JQEDOT, JETADOT, JQEDDOT)
  dxds =                odefun(rod, t, s, Q, r, xi, eta, xidot, etadot, xiddot, jQ, jr, jqe, jeta, jqedot, jetadot, jqeddot);
  
% Dispatch to ODE function without sensitivity
else
  %     RECONSTRUCTION(ROD, T, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT)
  dxds =        odefun(rod, t, s, Q, r, xi, eta, xidot, etadot, xiddot);
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
