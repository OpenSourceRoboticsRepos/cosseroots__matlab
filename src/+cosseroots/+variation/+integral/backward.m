function varargout = backward(rod, t, g1, qe, eta1, qedot, eta1dot, qeddot, F1, options)%#codegen
%% BACKWARD 
%
% [S, Y] = BACKWARD(ROD, T, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, F1)
%
% [S, Y] = BACKWARD(ROD, T, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, F1, OPTIONS)
%
% SOL = BACKWARD(___)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate backward
%                           kinematics.
%
%   G1                      7x1 homogeneous transformations of configuration of
%                           distal cross section.
%
%   QE                      Ex1 vector of elastic positions.
%
%   ETA1                    6x1 vector of distal twists.
%
%   QEDOT                   Ex1 vector of elastic velocities.
%
%   ETA1DOT                 6x1 vector of distal twist velocities.
%
%   QEDDOT                  Ex1 vector of elastic accelerations.
%
%   F1                      Force on rod at S = 1 in local frame.
%
%   OPTIONS                 Options structure compatible with `ODEXY`.
%
% Outputs:
%
%   S                       Nx1 array of path coordinates.
%
%   Y                       Nx(25+E) array of rod's state.
%
%   SOL                     Solution structure that can be used with DEVAL to
%                           evaluate the state at intermediate points on the
%                           integrating interval.
%
% See also:
%   ODE45 ODESET COSSEROOTS.KINEMATICS.INTEGRAL.FORWARD
%   COSSEROOTS.KINEMATICS.INTEGRAL.RECONSTRUCTION



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-04-21
% Changelog:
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
%       * Fix bug in calculation of initial values of Jacobian for sensitivity
%       ODE
%       * Renaming of internal variables
%   2022-02-14
%       * Add support for providing values of Jacobian WRT X at distal end. This
%       is needed to correctly populate the TIDM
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

% BACKWARD(ROD, T, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, F1)
% BACKWARD(ROD, T, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, F1, OPTIONS)
narginchk(9, 10);

% BACKWARD(___)
% SOL = BACKWARD(___)
% [T, Y] = BACKWARD(___)
nargoutchk(0, 2);

% BACKWARD(ROD, T G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, F1)
if nargin < 10 || isempty(options)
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

% Quick variables
nqe = rod.NQe;

% Convert transformation of rod tip into quaternion and into position
Q1 = tform2quat(g1(:,1));
R1 = tform2rotm(g1(:,1));
r1 = tform2trans(g1(:,1));

% Transform distal force in global frame into body frame
% @TODO Change F1 to be a callback of form F1(T, G1, ETA1)
F10 = transpose(adg(quat2tform(Q1))) * F1(:,1);

% Initial state
x0 = [ ...
  Q1(:,1) ; ...           % 4   x 1 
  r1(:,1) ; ...           % 3   x 1
  eta1(:,1) ; ...         % 6   x 1
  eta1dot(:,1) ; ...      % 6   x 1
  F10 ; ...               % 6   x 1
  zeros(nqe, 1) ; ...     % nqe x 1
];

% Span of integration
xspan = [ 1.0 , 0.0 ];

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

% Get configuration and Jacobian matrices from state vector
[Q, r, eta, etadot, l, qa] = unbundle(x, 4, 3, 6, 6, 6, nqe);

%    BACKWARD(ROD, T, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, L, QA)
dxds = cosseroots.ode.kinematics.backward( ...
    rod ...
  , t, s ...
  , Q, r, xi ...
  , eta, xidot ...
  , etadot, xiddot ...
  , l, qa ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
