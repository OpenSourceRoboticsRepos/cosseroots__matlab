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
% Date: 2022-04-21
% Changelog:
%   2022-04-21
%       * Initial release as outsource code from
%       `cosseroots.kinematics.reconstruction`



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
  , 'Solver', @ode45 ...
);
[options, solver, config] = cosseroots.ode.arguments(mergestructs(defaultopt, options));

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

% Extend initial state with initial sensitivities / Jacobians
x0 = [ x0 , eye(13, 13) , zeros(13, 2 * rod.NQe)];
% And turn it all into a column vector
x0 = x0(:);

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
[Q, r, eta, dy_dy0, dy_dp] = unbundle(x, 4, 3, 6, [13, 13], [13, 2 * nqe]);
etadot = 0 .* eta;

% Populate non-existing accelerations
jqeddot = zeros(19, nqe);

% Split padded solution Jacobian into its sub-Jacobians
[jQ, jr, jeta, jetadot] = splitjy0(blkdiag(dy_dy0, zeros(6, 6)));

% Split padded parameter Jacobian into its sub-Jacobians
[jqe, jqedot] = splitjp([ dy_dp ; zeros(6, 2 * nqe)], nqe);

% Call ODE
dxds = cosseroots.ode.sensitivity.reconstruction( ...
    rod ...
  , t, s ...
  , Q, r, xi ...
  , eta, xidot ...
  , etadot, xiddot ...
  , jQ, jr, jqe ...
  , jeta, jqedot ...
  , jetadot, jqeddot ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
