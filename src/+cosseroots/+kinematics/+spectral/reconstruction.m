function y = reconstruction(rod, t, xk, xe, s, options)%#codegen
%% RECONSTRUCTION Reconstruct kinematic quantities along the path
%
% Y = RECONSTRUCTION(ROD, T, XK, XE, S)
%
% Y = RECONSTRUCTION(ROD, T, XK, XE, S, OPTIONS)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to solve reconstruction
%                           kinematics.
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
%   S                       1xN array of path coordinates at which to
%                           reconstruct the kinematic quantities.
%
%   OPTIONS                 Options structure compatible with `ODESPEC`.
%
% Outputs:
%
%   Y                       19xN array of reconstructed rod state.
%
% See also:
%   ODESPEC ODESET COSSEROOTS.KINEMATICS.SPECTRAL.BACKWARD
%   COSSEROOTS.KINEMATICS.SPECTRAL.FORWARD COSSEROOTS.ODE



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-12
% Changelog:
%   2022-08-12
%       * Fix incorrect setting of integration boundaries. Now, the values are
%       fixed at [ 0.0 , 1.0 ] for a forward reconstruction i.e., if `S` is
%       increasing, otherwise fixed to [ 1.0 , 0.0 ] if `S` is decreasing
%   20220-08-09
%       * Replace `TWISTUNIT` with `TWISTZERO`
%   2022-07-27
%       * Change behavior of function to reconstruct all kinematic quantities
%       along the path coordinate.
%   2022-05-02
%       * Update function signature to accept new COSSEROOTS.STATE structures
%       make function interface cleaner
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
%       * Fix H1 documentation
%   2022-02-02
%       * Replace argument `VARARGIN` by `OPTIONS` structure
%   2022-02-01
%       * Fix implementation of spectral integration method
%       * Unify function interface with
%       `COSSEROOTS.KINEMATICS.INTEGRAL.RECONSTRUCTION`
%       * Set default number of nodes to 31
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

% RECONSTRUCTION(ROD, T, XK, XE, S)
% RECONSTRUCTION(ROD, T, XK, XE, S, OPTIONS)
narginchk(5, 6);

% RECONSTRUCTION(___)
% Y = RECONSTRUCTION(___)
nargoutchk(0, 1);

% RECONSTRUCTION(ROD, T, XK, XE, S)
if nargin < 6 || isempty(options)
  options = struct();
end

% Ensure path coordinate is at least two values
if length(s) < 2
  error('COSSEROOTS:RECONSTRUCTION:InvalidSizeS', 'Invalid size for path vector `S`. Must be at least two elements but was %d.', numel(s));
end



%% Algorithm

% Options for spectral integration
options = mergestructs( ...
    struct( ...
        'Nodes', 31 ...
      , 'NoChecks', true ...
    ) ...
  , options ...
);

% Number of nodes
nn = options.Nodes;

% Span of integration
% In case of a decreasing path vector, we will integrate on the backward
% abscissae
if sign(s(end) - s(1)) < 0
  sspan = [ 1.0 , 0.0 ];

% In case of an increasing path vector, we will integrate on the forward
% abscissae
else
  sspan = [ 0.0 , 1.0 ];
  
end
sout  = flip(chebpts2(nn - 1, sspan), 2);

% Parameter structure
p_ = struct('rod', [], 'time', t);
p_.rod = rod;



%% Strain

% Evaluate strains
[xi, xidot, xiddot] = cosseroots.kinematics.strains( ...
    p_.rod ...
  , sout ...
  , xe.q, xe.qdot, xe.qddot ...
);

% Build state of strain coordinates
xd_ = cosseroots.state.deformation(xi, xidot, xiddot);



%% Integration

% Initialize state of integration
xk_ = cosseroots.state.kinematics( ...
    tformunit(nn) ...
  , twistzero(nn) ...
  , twistzero(nn) ...
);
% Initial value of integration
xk_0 = cosseroots.state.kinematics( ...
    xk.g(:,1) ...
  , xk.eta(:,1) ...
  , xk.etadot(:,1) ...
);

% Quaternion
[~, Q] = odespec( ...
    @(s) cosseroots.ode.kinematics.q(sout, xk_, xd_, p_) ...
  , sspan ...
  , tform2quat(xk_0.g) ...
  , options ...
);
xk_.g(0 + [1,2,3,4],:) = quatnormalized(transpose(Q));

% Positions
[~, r] = odespec( ...
    @(s) cosseroots.ode.kinematics.r(sout, xk_, xd_, p_) ...
  , sspan ...
  , tform2trans(xk_0.g) ...
  , options ...
);
xk_.g(4 + [1,2,3],:) = transpose(r);

% Twists
[~, eta] = odespec( ...
  @(s) cosseroots.ode.kinematics.eta(sout, xk_, xd_, p_) ...
  , sspan ...
  , xk_0.eta ...
  , options ...
);
xk_.eta = transpose(eta);

% Twists velocities
[~, etadot] = odespec( ...
  @(s) cosseroots.ode.kinematics.etadot(sout, xk_, xd_, p_) ...
  , sspan ...
  , xk_0.etadot ...
  , options ...
);
xk_.etadot = transpose(etadot);



%% Make Output

% First, create a structure that can be understood by ODESPEC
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

% Build output state vector
yout = flip(transpose([ ...
  xk_.g ; ...
  xk_.eta ; ...
  xk_.etadot ; ...
]), 1);

% Create the correct output structure for ODESPEC
solver_output = odespec_finalize( ...
    sout ...
  , yout ...
  , sol ...
);

% Y = RECONSTRUCTION(___)
% Evaluate solution along the desired path coordinates
y = deval(solver_output{1}, s);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
