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
%       * Initial release as outsource code from `cosseroots.kinematics.backward`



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

% Obtain initial values of ODE from given initial values
[jy0, jp] = backward_j0(rod, t, g1, eta1, eta1dot, F1);

% Extend initial state with initial sensitivities / Jacobians
x0 = [ x0 , jy0 , jp ];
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

% Get configuration and Jacobian matrices from state vector
ny = 25 + nqe;
np = 3 * nqe;
[Q, r, eta, etadot, l, qa, dy_dy0, dy_dp] = unbundle(x, 4, 3, 6, 6, 6, nqe, [ny, ny], [ny, np]);

% Split padded solution Jacobian into its sub-Jacobians
[jQ, jr, jeta, jeteadot, jl, jqa] = splitjy0(dy_dy0);

% Split padded parameter Jacobian into its sub-Jacobians
[jqe, jqedot, jqeddot] = splitjp(dy_dp, nqe);

% Call ODE
dxds = cosseroots.ode.sensitivity.backward( ...
    rod ...
  , t, s ...
  , Q, r, xi ...
  , eta, xidot ...
  , etadot, xiddot ...
  , l, qa ...
  , jQ, jr, jqe ...
  , jeta, jqedot ...
  , jeteadot, jqeddot ...
  , jl, jqa ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
