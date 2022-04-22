function varargout = backward(rod, t, g1, qe, eta1, qedot, eta1dot, qeddot, varnu0, varqe, F1, options)%#codegen
%% BACKWARD 
%
% [S, Y] = BACKWARD(ROD, T, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, VARNU0, VARQE, F1)
%
% [S, Y] = BACKWARD(ROD, T, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, VARNU0, VARQE, F1, OPTIONS)
%
% SOL = BACKWARD(___)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate backwards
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
%   OPTIONS                 Options structure compatible with `ODESPEC`.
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
%   ODESPEC ODESET COSSEROOTS.KINEMATICS.SPECTRAL.FORWARD
%   COSSEROOTS.KINEMATICS.SPECTRAL.RECONSTRUCTION COSSEROOTS.ODE



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-04-22
% Changelog:
%   2022-04-22
%       * Initial release as adjusted copy of
%       `cosseroots.kinematics.spectral.backward`



%% Parse arguments

% BACKWARD(ROD, T, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, VARNU0, VARQE, F1)
% BACKWARD(ROD, T, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, VARNU0, VARQE, F1, OPTIONS)
narginchk(11, 12);

% BACKWARD(___)
% SOL = BACKWARD(___)
% [T, Y] = BACKWARD(___)
nargoutchk(0, 2);

% BACKWARD(ROD, T, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, VARNU0, VARQE, F1)
if nargin < 12 || isempty(options)
  options = struct();
end

% SOL = BACKWARD(___)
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

% Number of elastic cordinates of rod
nqe = rod.NQe;

% Path coordinate that goes out
sout = flip(chebpts2(nn - 1, [ 1.0 , 0.0 ]), 2);

% Evaluate strains
[xi, xidot, xiddot] = cosseroots.kinematics.strains(rod, sout, qe, qedot, qeddot);

% Convert transformation of rod tip into quaternion and into position
Q1 = tform2quat(g1);
R1 = tform2rotm(g1);
r1 = tform2trans(g1);

% Initialize arrays
Q = zeros(4, nn);
r = zeros(3, nn);
eta = zeros(6, nn);
etadot = zeros(6, nn);
lambda = zeros(6, nn);
qa = zeros(rod.NQe, nn);

% Quaternion
[~, Q] = odespec( ...
    @(s) cosseroots.ode.kinematics.q(rod, t, sout, Q, r, xi, eta, xidot, etadot, xiddot) ...
  , [ 1.0 , 0.0 ] ...
  , Q1 ...
  , options ...
);
Q = quatnormalized(transpose(Q));

% Positions
[~, r] = odespec( ...
    @(s) cosseroots.ode.kinematics.r(rod, t, sout, Q, r, xi, eta, xidot, etadot, xiddot) ...
  , [ 1.0 , 0.0 ] ...
  , r1 ...
  , options ...
);
r = transpose(r);

% Twists
[~, eta] = odespec( ...
  @(s) cosseroots.ode.kinematics.eta(rod, t, sout, Q, r, xi, eta, xidot, etadot, xiddot) ...
  , [ 1.0 , 0.0 ] ...
  , eta1 ...
  , options ...
);
eta = transpose(eta);

% Accelerations
[~, etadot] = odespec( ...
  @(s) cosseroots.ode.kinematics.etadot(rod, t, sout, Q, r, xi, eta, xidot, etadot, xiddot) ...
  , [ 1.0 , 0.0 ] ...
  , eta1dot ...
  , options ...
);
etadot = transpose(etadot);

% Internal stresses
[~, lambda] = odespec( ...
  @(s) cosseroots.ode.kinematics.lambda(rod, t, sout, Q, r, xi, eta, xidot, etadot, xiddot, lambda) ...
  , [ 1.0 , 0.0 ] ...
  ... % @TODO Change F1 to be a callback of form F1(T, G1, ETA1)
  , adginv(quat2tform(Q1)) * F1 ...
  , options ...
);
lambda = transpose(lambda);

% Generalized internal strains
[~, qa] = odespec( ...
  @(s) cosseroots.ode.kinematics.qa(rod, t, sout, Q, r, xi, eta, xidot, etadot, xiddot, lambda, qa) ...
  , [ 1.0 , 0.0 ] ...
  , zeros(nqe, 1) ...
  , options ...
);
qa = transpose(qa);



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
    , @cosseroots.ode.kinematics.lambda ...
    , @cosseroots.ode.kinematics.qa ...
  };
  sol.extdata.options = options;
  sol.extdata.varargin = {};

end

% Build output state vector
yout = flip(transpose([ Q ; r ; eta ; etadot ; lambda ; qa ]), 1);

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
