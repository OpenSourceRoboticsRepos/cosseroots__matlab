function y0 = backward(rod, t, xk, xe, F1, options)%#codegen
%% BACKWARD Perform backward integration of forces and generalized strains
%
% Y0 = BACKWARD(ROD, T, XK, XE, F1) integrates the backward ODE on the
% decreasing interval S = [ 1.0 , 0.0 ] for distal state XK, elastic coordinates
% XEa, and under distal load F1 in body coordinates.
%
% Y0 = BACKWARD(ROD, T, XK, XE, F1, OPTIONS) additionally passes options
% structure to the underlying spectral integrator.
%
% To obtain any of the kinematic quantities (G, ETA, ETADOT) at arbitrary
% positions along the rod, use the function `KINEMATICS.RECONSTRUCTION` with
% appropriate inputs to reconstruct these quantities.
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to solve backward kinematics.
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
%   F1                      6x1 vector of distal force in body frame.
%
%   OPTIONS                 Options structure compatible with `ODESPEC`.
%
% Outputs:
%
%   Y0                      (25+E)x1 array of rod's state at S = 0.0.
%
% See also:
%   ODESPEC ODESET COSSEROOTS.KINEMATICS.SPECTRAL.FORWARD
%   COSSEROOTS.KINEMATICS.SPECTRAL.RECONSTRUCTION COSSEROOTS.ODE
%   COSSEROOTS.KINEMATICS.RECONSTRUCTION



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-09
% Changelog:
%   20220-08-09
%       * Replace `TWISTUNIT` with `TWISTZERO`
%   2022-08-01
%       * Fix incorrect sign of output values of backward kinematics projection
%   2022-07-26
%       * Change behavior of function: Now only returns one output which is the
%       result of the forward projection through the rod. To obtain all of the
%       kinematic quantities (G, ETA, ETADOT) along the rod path, the user
%       should use `KINEMATICS.RECONSTRUCTION` from now on.
%   2022-07-25
%       * Fix H1 documentation
%   2022-07-21
%       * Bugfix using deprecated `COSSEROOTS.STATE.BACKWARD` structure and
%       replace it by `COSSEROOTS.STATE.KINEMATICS` respectively by
%       `COSSEROOTS.STATE.EFFORT`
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
%       * Unify function interface with `COSSEROOTS.KINEMATICS.INTEGRAL.BACKWARD`
%       * Set default number of nodes to 31
%       * Fix H1 documentation
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%       * Replace `BOYER2021.CART2TFORM` by `CART2TFORM`
%       * Replace `BOYER2021.ADY` by `ADY`
%       * Remove output arguments `TE`, `YE`, and `IE`
%   2022-01-24
%       * Update syntax to match object's of class `BOYER2021.BODY.ROD`
%   2022-01-21
%       * Code cleanup
%   2022-01-20
%       * Use `BOYER2021.BASIS` for evaluation of the shape/basis function
%   2022-01-18
%       * Initial release



%% Parse arguments

% BACKWARD(ROD, T, XK, XJ, F1)
% BACKWARD(ROD, T, XK, XJ, F1, OPTIONS)
narginchk(5, 6);

% BACKWARD(___)
% Y = BACKWARD(___)
nargoutchk(0, 1);

% BACKWARD(ROD, T, XK, XJ, F1)
if nargin < 6 || isempty(options)
  options = struct();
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

% Number of elastic cordinates of rod
nqe = rod.NQe;

% Path coordinate that goes out
sspan = [ 1.0 , 0.0 ];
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

% Build state of deformation coordinates
xd_ = cosseroots.state.deformation(xi, xidot, xiddot);



%% Kinematic quantities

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

% Accelerations
[~, etadot] = odespec( ...
  @(s) cosseroots.ode.kinematics.etadot(sout, xk_, xd_, p_) ...
  , sspan ...
  , xk_0.etadot ...
  , options ...
);
xk_.etadot = transpose(etadot);



%% Forces/actuation

% Initialize state of integration
xf_ = cosseroots.state.effort( ...
    zeros(6, nn) ...
  , zeros(nqe, nn) ...
);
% Initial value of integration
xf_0 = cosseroots.state.effort( ...
    F1(:,1) ...
  , zeros(nqe, 1) ...
);

% Internal stresses
[~, lambda] = odespec( ...
  @(s) cosseroots.ode.kinematics.lambda(sout, xk_, xd_, xf_, p_) ...
  , sspan ...
  , xf_0.f ...
  , options ...
);
xf_.f = transpose(lambda);

% Generalized internal strains
[~, qa] = odespec( ...
  @(s) cosseroots.ode.kinematics.qa(sout, xk_, xd_, xf_, p_) ...
  , sspan ...
  , xf_0.qa ...
  , options ...
);
xf_.qa = transpose(qa);



%% Make Outputs

% Build output vectors
% Y0 = BACKWARD(___)
y0 = [ ...
  -xf_.f(:,end) ; ...
  -xf_.qa(:,end)  + ...
                  + rod.GeneralizedDampingMatrix   * xe.qdot + ...
                  + rod.GeneralizedStiffnessMatrix * xe.q ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
