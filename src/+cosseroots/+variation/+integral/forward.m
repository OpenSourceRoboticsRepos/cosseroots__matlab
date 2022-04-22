function varargout = forward(rod, t, g0, qe, eta0, qedot, eta0dot, qeddot, options)%#codegen
%% FORWARD 
%
% [S, Y] = FORWARD(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT)
%
% [S, Y] = FORWARD(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, OPTIONS)
%
% SOL = FORWARD(___)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate forward kinematics.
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
%   ETA0DOT                 6x1 vector of proximal twist velocities.
%
%   QEDDOT                  Ex1 vector of elastic accelerations.
%
%   OPTIONS                 Options structure compatible with `ODEXY`.
%
% Outputs:
%
%   S                       Nx1 array of path coordinates.
%
%   Y                       Nx19 array of rod's state.
%
%   SOL                     Solution structure that can be used with DEVAL to
%                           evaluate the state at intermediate points on the
%                           integrating interval.
%
% See also:
%   ODE45 ODESET COSSEROOTS.KINEMATICS.INTEGRAL.BACKWARD
%   COSSEROOTS.KINEMATICS.INTEGRAL.RECONSTRUCTION



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-04-22
% Changelog:
%   2022-04-22
%       * Initial release as copy from `cosseroots.kinematics.spectral.forward`
%   2022-04-21
%       * Remove option `Sensitivity` since this is now in package
%       `cosseroots.sensitivity`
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

% FORWARD(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT)
% FORWARD(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, OPTIONS)
narginchk(8, 9);

% FORWARD(___)
% SOL = FORWARD(___)
% [T, Y] = FORWARD(___)
nargoutchk(0, 2);

% FORWARD(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT)
if nargin < 9 || isempty(options)
  options = struct();
end



%% Algorithm

% Default options to ODE solver
defaultopt = struct( ...
    'AbsTol', 1e-6 ...
  , 'RelTol', 1e-6 ...
  , 'Solver', @ode45 ...
);
[options, solver, config] = cosseroots.ode.arguments(mergestructs(defaultopt, options));

% Parameter state
p = bundle(rod.MassMatrix, qe, qedot, qeddot);

% Convert transformation of rod basis into quaternion and into position
Q0 = tform2quat(g0);
R0 = tform2rotm(g0);
r0 = tform2trans(g0);

% Initial state
x0 = [ ...
  Q0(:) ; ...
  r0(:) ; ...
  eta0(:) ; ...
  eta0dot(:) ; ...
];

% Span of integration
xspan = [ 0.0 , 1.0 ];

% Integrate
[varargout{1:nargout}] = solver( ...
    @odewrapper ...
  , xspan ...
  , x0 ...
  , odeset(options) ...
  , rod, t, p ...
);


end


function dxds = odewrapper(s, x, rod, t, p)
%% ODEWRAPPER



% Quick variables
nqe = rod.NQe;

% Get elastic coordinates
[~, qe, qedot, qeddot] = unbundle(p, [6, 6], nqe, nqe, nqe);

% Evaluate strains
[xi, xidot, xiddot] = cosseroots.kinematics.strains(rod, s, qe, qedot, qeddot);

% Get configuration and Jacobian matrix (as vector) from state vector
[Q, r, eta, etadot] = unbundle(x, 4, 3, 6, 6);

% Call ODE
dxds = cosseroots.ode.kinematics.forward( ...
    rod ...
  , t, s ...
  , Q, r, xi ...
  , eta, xidot ...
  , etadot, xiddot ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
