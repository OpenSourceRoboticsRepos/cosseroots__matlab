function [F0, Qa] = backward(rod, t, k, q, F1, options)%#codegen
%% BACKWARD Perform backward integration of forces and generalized strains
%
% [F0, QA] = BACKWARD(ROD, T, K, Q, F1) integrates the backward ODE on the decreasing
% interval S = [ 1.0 , 0.0 ] for distal state K, elastic coordinates Q, and
% under distal load F1 in body coordinates.
%
% [F0, QA] = BACKWARD(ROD, T, K, Q, F1, OPTIONS) additionally passes options structure
% to the underlying spectral integrator.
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
%   F1                      6x1 vector of distal force in body frame.
%
%   OPTIONS                 Options structure compatible with `ODESPEC`.
%
% Outputs:
%
%   F0                      6x1 vector of actuation forces at proximal cross
%                           section s == 0.
%
%   QA                      Qx1 vector of internal actuation forces at s == 0.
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

% BACKWARD(ROD, T, K, Q, F1)
% BACKWARD(ROD, T, K, Q, F1, OPTIONS)
narginchk(5, 6);

% BACKWARD(___)
% [F0, QA] = BACKWARD(___)
nargoutchk(2, 2);

% BACKWARD(ROD, T, K, Q, F1)
if nargin < 6 || isempty(options)
  options = struct();
end

% Make sure state inputs are the correct format
k = raw(RigidBodyState.cast(k));
q = raw(fill(JointState(rod), q));



%% Algorithm

% Options for spectral integration
specopts = struct( ...
    'Nodes'     , 31 ...
  , 'SkipChecks', true ...
) * options;

% Number of nodes
nn = specopts.Nodes;

% Number of elastic cordinates of rod
nq = rod.NQ;

% Path coordinate that goes out
sspan = [ 1.0 , 0.0 ];
sout  = flip(chebpts2(nn - 1, sspan), 2);

% Parameter structure
p_ = struct( ...
    'rod', rod ...
  , 'time', t ...
);



%% Strain

% Evaluate strains
[xi, xidot, xiddot] = cosseroots.kinematics.strain( ...
    rod ...
  , sout ...
  , q ...
);

% Build state of deformation coordinates
d_ = cat(1, xi, xidot, xiddot);



%% Kinematic quantities

% Initialize state of integration
k_ = repmat(cat(1, tformzero(), twistzero(), twistzero()), [ 1, nn ]);
% Initial value of integration
k_0 = k(:,1);

% Quaternion
[~, Q] = odespec( ...
    @(s) cosseroots.ode.kinematics.q(sout, k_, d_, p_) ...
  , sspan ...
  , tform2quat(state2pos(k_0)) ...
  , specopts ...
);
k_(1:4,:) = quatnormalized(transpose(Q));

% Positions
[~, r] = odespec( ...
    @(s) cosseroots.ode.kinematics.r(sout, k_, d_, p_) ...
  , sspan ...
  , tform2trans(state2pos(k_0)) ...
  , specopts ...
);
k_(5:7,:) = transpose(r);

% Twists
[~, eta] = odespec( ...
  @(s) cosseroots.ode.kinematics.eta(sout, k_, d_, p_) ...
  , sspan ...
  , state2vel(k_0) ...
  , specopts ...
);
k_(8:13,:) = transpose(eta);

% Accelerations
[~, etadot] = odespec( ...
  @(s) cosseroots.ode.kinematics.etadot(sout, k_, d_, p_) ...
  , sspan ...
  , state2acc(k_0) ...
  , specopts ...
);
k_(14:19,:) = transpose(etadot);



%% Forces/actuation

% Initialize state of integration
e_ = repmat(zeros(6 + nq, 1), [ 1 , nn ]);
% Initial value of integration
e_0 = cat(1, F1(:,1), zeros(nq, 1));

% Internal stresses
[~, lambda] = odespec( ...
  @(s) cosseroots.ode.kinematics.lambda(sout, k_, d_, e_, p_) ...
  , sspan ...
  , force2inertial(e_0) ...
  , specopts ...
);
e_(1:6,:) = transpose(lambda);

% Generalized internal strains
[~, qa] = odespec( ...
  @(s) cosseroots.ode.kinematics.qa(sout, k_, d_, e_, p_) ...
  , sspan ...
  , force2actuation(e_0) ...
  , specopts ...
);
e_(7:end,:) = transpose(qa);



%% Make Outputs

% Proximal forces
F0 = -e_(1:6,end);
% Internal actuation forces
Qa = -e_(7:end,end) + ...
                    + rod.GeneralizedDampingMatrix   * state2vel(q) + ...
                    + rod.GeneralizedStiffnessMatrix * state2pos(q) ; ...


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
