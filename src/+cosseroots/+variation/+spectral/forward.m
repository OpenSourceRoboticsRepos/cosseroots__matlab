function varargout = forward(rod, t, g0, qe, eta0, qedot, eta0dot, qeddot, varnu0, varqe, options)%#codegen
%% FORWARD 
%
% [S, Y] = FORWARD(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, VARNU0, VARQE)
%
% [S, Y] = FORWARD(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, VARNU0, VARQE, OPTIONS)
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
%   OPTIONS                 Options structure compatible with `ODESPEC`.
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
%   ODESPEC ODESET COSSEROOTS.KINEMATICS.SPECTRAL.BACKWARD
%   COSSEROOTS.KINEMATICS.SPECTRAL.RECONSTRUCTION COSSEROOTS.ODE



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-04-22
% Changelog:
%   2022-04-22
%       * Initial release as adjusted copy of
%       `cosseroots.kinematics.spectral.forward`



%% Parse arguments

% FORWARD(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, VARNU0, VARQE)
% FORWARD(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, VARNU0, VARQE, OPTIONS)
narginchk(10, 11);

% FORWARD(___)
% SOL = FORWARD(___)
% [T, Y] = FORWARD(___)
nargoutchk(0, 2);

% FORWARD(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, VARNU0, VARQE)
if nargin < 11 || isempty(options)
  options = struct();
end

% SOL = FORWARD(___)
output_sol = nargout <= 1;



%% Algorithm

% Options for spectral integration
options = mergestructs( ...
    struct( ...
      'Nodes', 31 ...
    ) ...
  , options ...
);

% Number of nodes
nn = options.Nodes;

% Path coordinate that goes out
sout = flip(chebpts2(nn - 1, [ 0.0 , 1.0 ]), 2);

% Evaluate strains
[xi, xidot, xiddot] = cosseroots.kinematics.strains(rod, sout, qe, qedot, qeddot);

% Convert transformation of rod basis into quaternion and into position
Q0 = tform2quat(g0);
R0 = tform2rotm(g0);
r0 = tform2trans(g0);

% Initialize arrays
Q = zeros(4, nn);
r = zeros(3, nn);
eta = zeros(6, nn);
etadot = zeros(6, nn);

% Quaternion
[~, Q] = odespec( ...
    @(s) cosseroots.ode.kinematics.q(rod, t, sout, Q, r, xi, eta, xidot, etadot, xiddot) ...
  , [ 0.0 , 1.0 ] ...
  , Q0 ...
  , options ...
);
Q = quatnormalized(transpose(Q));

% Positions
[~, r] = odespec( ...
    @(s) cosseroots.ode.kinematics.r(rod, t, sout, Q, r, xi, eta, xidot, etadot, xiddot) ...
  , [ 0.0 , 1.0 ] ...
  , r0 ...
  , options ...
);
r = transpose(r);

% Twists
[~, eta] = odespec( ...
  @(s) cosseroots.ode.kinematics.eta(rod, t, sout, Q, r, xi, eta, xidot, etadot, xiddot) ...
  , [ 0.0 , 1.0 ] ...
  , eta0 ...
  , options ...
);
eta = transpose(eta);

% Accelerations
[~, etadot] = odespec( ...
  @(s) cosseroots.ode.kinematics.etadot(rod, t, sout, Q, r, xi, eta, xidot, etadot, xiddot) ...
  , [ 0.0 , 1.0 ] ...
  , eta0dot ...
  , options ...
);
etadot = transpose(etadot);



%% Create output

sol = [];
if output_sol
  sol = struct();
  sol.solver = 'odespec';
  sol.extdata.odefun = { ...
      @cosseroots.ode.kinematics.q ...
    , @cosseroots.ode.kinematics.r ...
    , @cosseroots.ode.kinematics.eta ...
    , @cosseroots.ode.kinematics.etadot ...
  };
  sol.extdata.options = options;
  sol.extdata.varargin = {};

end

% Build output state vector
yout = flip(transpose([ Q ; r ; eta ; etadot ]), 1);

% Finalize result
solver_output = odespec_finalize( ...
    sout ...
  , yout ...
  , sol ...
);

% Assign outputs
if nargout > 0
  varargout = solver_output;
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
