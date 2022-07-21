function varargout = forward(rod, t, xk, xe, options)%#codegen
%% FORWARD 
%
% FORWARD(ROD, T, XK, XE)
%
% FORWARD(ROD, T, XK, XE, OPTIONS)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to solve forward kinematics.
%
%   XK                      Kinematic state structure with fields
%                             g       7x1
%                             eta     6x1
%                             etadot  6x1
%
%   XE                      Joint state structure with fields
%                             q       Ex1
%                             qd      Ex1
%                             qddot   Ex1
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
% Date: 2022-07-21
% Changelog:
%   2022-07-21
%       * Bugfix using deprecated `COSSEROOTS.STATE.FORWARD` structure and
%       replace it by `COSSEROOTS.STATE.KINEMATICS`
%   2022-05-02
%       * Update function signature to accept new COSSEROOTS.STATE structures
%       make function interface cleaner
%   2022-04-22
%       * Remove argument `F0`
%   2022-04-21
%       * Update ODE callbacks to new location in `cosseroots.ode.kinematics`
%       subpackage
%   2022-03-18
%       * Fix calls to ODE functions missing argument `T`
%   2022-03-14
%       * Add argument `T`
%   2022-03-11
%       * Update H1 documentation: fix help for dimensions of inputs/outputs
%       * Update H1 documentation
%       * Replace all occurences of `HTP*` with `TFORM*` to stay consistent with
%       MATLAB's robotics toolbox
%   2022-03-01
%       * Update H1 documentation
%   2022-02-14
%       * Replace homogeneous transformation matrices by their parameter vector.
%       This now makes use of `htp*` instead of `tform*` functions
%       * Remove normalization of quaternions
%   2022-02-09
%       * Ensure quaternions are normalized
%   2022-02-05
%       * Code optimization by pre-allocating `YOUT` output array
%   2022-02-03
%       * Use ODE functions from `COSSEROOTS.ODE` package
%       * Mark all arguments required as this is the lowest-level function of
%       the kinematics model. The caller must know what they're doing
%       * Fix H1 documentation
%   2022-02-02
%       * Replace argument `VARARGIN` by `OPTIONS` structure
%   2022-02-01
%       * Fix implementation of spectral integration method
%       * Unify function interface with `COSSEROOTS.KINEMATICS.INTEGRAL.FORWARD`
%       * Set default number of nodes to 31XIDOT)
%       * Fix H1 documentation
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%       * Replace `BOYER2021.ADY` by `ADY`
%       * Make function name in declaration fit function name from file
%       * Fix H1 documentation and inline comments
%       * Remove output arguments `TE`, `YE`, and `IE`
%   2022-01-24
%       * Update syntax to match object's of class `BOYER2021.BODY.ROD`
%   2022-01-21
%       * Code cleanup
%   2022-01-18
%       * Initial release



%% Parse arguments

% FORWARD(ROD, T, XK, XE)
% FORWARD(ROD, T, XK, XE, OPTIONS)
narginchk(4, 5);

% FORWARD(___)
% SOL = FORWARD(___)
% [T, Y] = FORWARD(___)
nargoutchk(0, 2);

% FORWARD(ROD, T, XK, XE)
if nargin < 5 || isempty(options)
  options = struct();
end

% SOL = FORWARD(___)
output_sol = nargout <= 1;



%% Algorithm

% Options for spectral integration
options = mergestructs( ...
    struct( ...
        'Nodes', 31 ...
      , 'SSpan', [ 0.0 , 1.0 ] ...
    ) ...
  , options ...
);

% Number of nodes
nn = options.Nodes;

% Path coordinate that goes out
sspan = options.SSpan;
sout  = flip(chebpts2(nn - 1, sspan), 2);

% Parameter structure
p_ = struct('rod', [], 'time', t);
p_.rod = rod;

% Initialize state of integration
xk_ = cosseroots.state.kinematics( ...
    tformunit(nn) ...
  , twistunit(nn) ...
  , twistunit(nn) ...
);

% Evaluate strains
[xi, xidot, xiddot] = cosseroots.kinematics.strains( ...
    p_.rod ...
  , sout ...
  , xe.q, xe.qdot, xe.qddot ...
);

% Build state of deformation coordinates
xd_ = cosseroots.state.deformation(xi, xidot, xiddot);



%% Integration

% Initial state for integration
xk0 = cosseroots.state.kinematics( ...
    xk.g(:,1) ...
  , xk.eta(:,1) ...
  , xk.etadot(:,1) ...
);

% Quaternion
[~, Q] = odespec( ...
    @(s) cosseroots.ode.kinematics.q(sout, xk_, xd_, p_) ...
  , sspan ...
  , tform2quat(xk0.g) ...
  , options ...
);
xk_.g(0 + [1,2,3,4],:) = quatnormalized(transpose(Q));

% Positions
[~, r] = odespec( ...
    @(s) cosseroots.ode.kinematics.r(sout, xk_, xd_, p_) ...
  , sspan ...
  , tform2trans(xk0.g) ...
  , options ...
);
xk_.g(4 + [1,2,3],:) = transpose(r);

% Twists
[~, eta] = odespec( ...
  @(s) cosseroots.ode.kinematics.eta(sout, xk_, xd_, p_) ...
  , sspan ...
  , xk0.eta ...
  , options ...
);
xk_.eta = transpose(eta);

% Accelerations
[~, etadot] = odespec( ...
  @(s) cosseroots.ode.kinematics.etadot(sout, xk_, xd_, p_) ...
  , sspan ...
  , xk0.etadot ...
  , options ...
);
xk_.etadot = transpose(etadot);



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
yout = flip(transpose([ ...
  xk_.g ; ...
  xk_.eta ; ...
  xk_.etadot ; ...
]), 1);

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
