function [F0, Qa] = idm(rod, t, k, q, f1, options)%#codegen
%% IDM Inverse dynamics model for spectral kinematics
%
% [F0, QA] = IDM(ROD, T, K, Q, F1)
%
% [F0, QA] = IDM(ROD, T, K, Q, F1, OPTIONS)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate IDM.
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
%   F1                      6x1 vector of distal force in world frame.
%
%   OPTIONS                 Options structure compatible with ODESPEC.
%
% Outputs:
%
%   F0                      6x1 vector of actuation forces at proximal cross
%                           section s == 0.
%
%   QA                      Qx1 vector of internal actuation forces at s == 0.
%
% See also:
%   COSSEROOTS.KINEMATICS.FORWARD COSSEROOTS.KINEMATICS.BACKWARD ODESPEC



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-09
% Changelog:
%   20220-08-09
%       * Replace `TWISTUNIT` with `TWISTZERO`
%   2022-07-25
%       * Change argument `F1` to be expected given in world frame
%       * Rename internal variables
%   2022-05-02
%       * Remove option to return two output arguments F0 and QA
%       * Update function signature to accept new COSSEROOTS.STATE structures
%       make function interface cleaner
%   2022-03-14
%       * Add argument `T`
%   2022-03-11
%       * Update H1 documentation: fix help for dimensions of inputs/outputs
%       * Update H1 documentation
%       * Replace all occurences of `HTP*` with `TFORM*` to stay consistent with
%       MATLAB's robotics toolbox
%   2022-03-01
%       * Update H1 documentation
%   2022-02-22
%       * Expect distal force F1 to be given in world frame
%   2022-02-14
%       * Replace homogeneous transformation matrices by their parameter vector.
%       This now makes use of `htp*` instead of `tform*` functions
%       * Remove normalization of quaternions
%   2022-02-09
%       * Ensure quaternions are normalized
%   2022-02-03
%       * Mark all arguments required as this is the lowest-level function of
%       the IDM. The caller must know what they're doing
%       * Remove two output arguments and replace by a single one `F0QA`
%   2022-02-01
%       * Use variable length argument `-1` of `unbundle`
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%       * Replace `BOYER2021.CART2TFORM` by `CART2TFORM`
%   2021-12-14
%       * Move into package `BOYER2021.DYNAMICS`
%       * Add section "See also" in H1
%       * Rename variables of generalized strains to `QE`, `QEDOT`, `QEDDOT`
%       respectively to reduce ambiguity of variable with conventional
%       generalized coordinates Q or with a quaternion Q
%   2021-11-30
%       * Update to new order of arguments
%       * Update to common syntax and replace tuple `(Q0, R0)` with `G0`
%   2021-10-07
%       * Initial release



%% Parse Arguments

% IDM(ROD, T, K, Q, F1)
% IDM(ROD, T, K, Q, F1, OPTIONS)
narginchk(5, 6);

% [F0, QA] = IDM(___)
nargoutchk(2, 2);

% IDM(ROD, T, K, Q, F1)
if nargin < 6 || isempty(options)
  options = struct();
end

% Make sure state inputs are the correct format
k = double(k);
q = double(q);



%% Setup

% Options for spectral integration
specopts = struct( ...
    'Nodes'     , 31 ...
  , 'SkipChecks', true ...
) * options;

% Number of nodes
nn = specopts.Nodes;
% Number of elastic coordinates
nq = rod.NQ;

% Path coordinates for forward and backward integration
sspan_01 = [ 0.0 , 1.0 ];
sspan_10 = [ 1.0 , 0.0 ];
sout_01 = flip(chebpts2(nn - 1, sspan_01), 2);
sout_10 = flip(chebpts2(nn - 1, sspan_10), 2);

% Parameter structure
p_ = struct( ...
    'rod', rod ...
  , 'time', t ...
);



%% Deformations

% Evaluate strains along the backwards path
[xi, xidot, xiddot] = cosseroots.kinematics.strain( ...
    rod ...
  , sout_01 ...
  , q ...
);

% Build state of deformation coordinates
d_01 = cat(1, xi, xidot, xiddot);
d_10 = flip(d_01, 2);



%% Forward Projection

% Initialize state of integration
k_01 = repmat(cat(1, tformunit(), twistzero(), twistzero()), [ 1 , nn ]);

% Initial state for integration
k_01_0 = k(:,1);

% Quaternion
[A, b] = cosseroots.ode.kinematics.q(sout_10, k_01, d_01, p_);
[~, Q] = odespec( ...
    {A, b} ...
  , sspan_01 ...
  , tform2quat(state2pos(k_01_0)) ...
  , specopts ...
);
k_01(1:4,:) = quatnormalized(transpose(Q));

% Positions
[A, b] = cosseroots.ode.kinematics.r(sout_10, k_01, d_01, p_);
[~, r] = odespec( ...
    {A, b} ...
  , sspan_01 ...
  , tform2trans(state2pos(k_01_0)) ...
  , specopts ...
);
k_01(5:7,:) = transpose(r);

% Twists
[A, b] = cosseroots.ode.kinematics.eta(sout_10, k_01, d_01, p_);
[~, eta] = odespec( ...
    {A, b} ...
  , sspan_01 ...
  , state2vel(k_01_0) ...
  , specopts ...
);
k_01(8:13,:) = transpose(eta);

% Accelerations
[A, b] = cosseroots.ode.kinematics.etadot(sout_10, k_01, d_01, p_);
[~, etadot] = odespec( ...
    {A, b} ...
  , sspan_01 ...
  , state2acc(k_01_0) ...
  , specopts ...
);
k_01(14:19,:) = transpose(etadot);



%% Backward Projection

% Positions at end of rod
g1 = state2pos(k_01(:,end));

% Calculate distal force F1 in body frame
F1 = robotics.force.transform(f1(:,1), quat2tform(tform2quat(g1)));

% Initialization of states on the backward abscissae
k_10 = flip(k_01, 2);
e_10 = repmat(zeros(6 + nq, 1), [ 1 , nn ]);

% Initial state of backward efforts
e_10_0 = cat(1, F1, zeros(nq, 1));

% Internal stresses
[A, b] = cosseroots.ode.kinematics.lambda(sout_10, k_10, d_10, e_10, p_);
[~, lambda] = odespec( ...
    {A, b} ...
  , sspan_10 ...
  , state2inertial(e_10_0) ...
  , specopts ...
);
e_10(1:6,:) = transpose(lambda);

% Generalized internal strains
[A, b] = cosseroots.ode.kinematics.qa(sout_10, k_10, d_10, e_10, p_);
[~, qa] = odespec( ...
    {A, b} ...
  , sspan_10 ...
  , state2actuation(e_10_0) ...
  , specopts ...
);
e_10(7:end,:) = transpose(qa);



%% Obtain Outputs

% Proximal forces
F0 = -e_10(1:6,end);
% Internal actuation forces
Qa = -e_10(7:end,end) + ...
                      + rod.GeneralizedDampingMatrix   * state2vel(q) + ...
                      + rod.GeneralizedStiffnessMatrix * state2pos(q) ; ...


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
