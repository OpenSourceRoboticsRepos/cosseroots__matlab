function y = reconstruction(rod, t, k, q, sspan, options)%#codegen
%% RECONSTRUCTION Reconstruct kinematic quantities along the path
%
% Y = RECONSTRUCTION(ROD, T, K, Q, S)
%
% Y = RECONSTRUCTION(ROD, T, K, Q, S, OPTIONS)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to solve reconstruction
%                           kinematics.
%
%   K                       Kinematic state structure with fields
%                             g       7x1
%                             eta     6x1
%                             etadot  6x1
%
%   Q                       Joint state structure with fields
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
%   ODESPEC ODESET COSSEROOTS.KINEMATICS.BACKWARD COSSEROOTS.KINEMATICS.FORWARD
%   COSSEROOTS.ODE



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

% RECONSTRUCTION(ROD, T, K, Q, S)
% RECONSTRUCTION(ROD, T, K, Q, S, OPTIONS)
narginchk(5, 6);

% RECONSTRUCTION(___)
% Y = RECONSTRUCTION(___)
nargoutchk(0, 1);

% RECONSTRUCTION(ROD, T, K, Q, S)
if nargin < 6 || isempty(options)
  options = struct();
end

% Make sure state inputs are the correct format
k = double(k);
q = double(q);




%% Algorithm

% Options for spectral integration
specopts = struct( ...
    'Nodes'     , 31 ...
  , 'SkipChecks', true ...
) * options;

% Number of nodes
nn = specopts.Nodes;

% Span of integration
% In case of a decreasing path vector, we will integrate on the backward
% abscissae
if sign(sspan(end) - sspan(1)) < 0
  sint = [ 1.0 , 0.0 ];

% In case of an increasing path vector, we will integrate on the forward
% abscissae
else
  sint = [ 0.0 , 1.0 ];
  
end
sspec  = flip(chebpts2(nn - 1, sint), 2);

% Parameter structure
p_ = struct( ...
    'rod', rod ...
  , 'time', t ...
);



%% Strain

% Evaluate strains
[xi, xidot, xiddot] = cosseroots.kinematics.strain( ...
    rod ...
  , sspec ...
  , q ...
);

% Build state of strain coordinates
d_ = cat(1, xi, xidot, xiddot);



%% Integration

% Initialize state of integration
k_ = repmat(cat(1, tformzero(), twistzero(), twistzero()), [ 1 , nn ]);
% Initial value of integration
k_0 = k(:,1);

% Quaternion
[A, b] = cosseroots.ode.kinematics.q(sspec, k_, d_, p_);
[~, Q] = odespec( ...
    {A, b}  ...
  , sint ...
  , tform2quat(state2pos(k_0)) ...
  , specopts ...
);
k_(1:4,:) = quatnormalized(transpose(Q));

% Positions
[A, b] = cosseroots.ode.kinematics.r(sspec, k_, d_, p_);
[~, r] = odespec( ...
    {A, b} ...
  , sint ...
  , tform2trans(state2pos(k_0)) ...
  , specopts ...
);
k_(5:7,:) = transpose(r);

% Twists
[A, b] = cosseroots.ode.kinematics.eta(sspec, k_, d_, p_);
[~, eta] = odespec( ...
    {A, b} ...
  , sint ...
  , state2vel(k_0) ...
  , specopts ...
);
k_(8:13,:) = transpose(eta);

% Twists velocities
[A, b] = cosseroots.ode.kinematics.etadot(sspec, k_, d_, p_);
[~, etadot] = odespec( ...
    {A, b} ...
  , sint ...
  , state2acc(k_0) ...
  , specopts ...
);
k_(14:19,:) = transpose(etadot);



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
sol.extdata.options = specopts;
sol.extdata.varargin = {};

% Assign X and Y of ODE to solution structure
sol.x = sspec;
sol.y = k_;

% Y = RECONSTRUCTION(___)
% Evaluate solution along the desired path coordinates
y = deval(sol, sspan);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
