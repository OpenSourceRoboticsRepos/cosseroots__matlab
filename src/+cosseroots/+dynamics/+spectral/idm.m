function F0Qa = idm(rod, t, xk, xe, f1, options)%#codegen
%% IDM Inverse dynamics model for spectral kinematics
%
% F0QA = IDM(ROD, T, XK, XE, F1)
%
% F0QA = IDM(ROD, T, XK, XE, F1, OPTIONS)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate IDM.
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
%   F1                      6x1 vector of distal force in world frame.
%
%   OPTIONS                 Options structure compatible with ODESPEC.
%
% Outputs:
%
%   F0QA                    (6+E)x1 vector of [ F0 ; Qa ] with
%                             F0  6x1 vector of proximal cross section stresses
%                             QA  Ex1 vector of generalized internal strains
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

% IDM(ROD, T, XK, XE, F1)
% IDM(ROD, T, XK, XE, F1, OPTIONS)
narginchk(5, 6);

% F0QA = IDM(___)
nargoutchk(0, 1);

% IDM(ROD, T, XK, XE, F1)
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
% Number of elastic coordinates
nqe = rod.NQe;

% Path coordinates for forward and backward integration
sspan_01 = [ 0.0 , 1.0 ];
sspan_10 = [ 1.0 , 0.0 ];
sout_01 = flip(chebpts2(nn - 1, sspan_01), 2);
sout_10 = flip(chebpts2(nn - 1, sspan_10), 2);

% Parameter structure
p_ = struct('rod', [], 'time', t);
p_.rod = rod;



%% Deformations

% Evaluate strains along the backwards path
[xi, xidot, xiddot] = cosseroots.kinematics.strains( ...
    p_.rod ...
  , sout_01 ...
  , xe.q, xe.qdot, xe.qddot ...
);

% Build state of deformation coordinates
xd_01 = cosseroots.state.deformation( ...
    xi ...
  , xidot ...
  , xiddot ...
);
xd_10 = cosseroots.state.deformation( ...
    flip(xi, 2) ...
  , flip(xidot, 2) ...
  , flip(xiddot, 2) ...
);



%% Forward Projection

% Initialize state of integration
xk_01 = cosseroots.state.kinematics( ...
    tformunit(nn) ...
  , twistzero(nn) ...
  , twistzero(nn) ...
);

% Initial state for integration
xk_01_0 = cosseroots.state.kinematics( ...
    xk.g(:,1) ...
  , xk.eta(:,1) ...
  , xk.etadot(:,1) ...
);

% Quaternion
[~, Q] = odespec( ...
    @(s) cosseroots.ode.kinematics.q(sout_10, xk_01, xd_01, p_) ...
  , sspan_01 ...
  , tform2quat(xk_01_0.g) ...
  , options ...
);
xk_01.g(0 + [1,2,3,4],:) = quatnormalized(transpose(Q));

% Positions
[~, r] = odespec( ...
    @(s) cosseroots.ode.kinematics.r(sout_10, xk_01, xd_01, p_) ...
  , sspan_01 ...
  , tform2trans(xk_01_0.g) ...
  , options ...
);
xk_01.g(4 + [1,2,3],:) = transpose(r);

% Twists
[~, eta] = odespec( ...
  @(s) cosseroots.ode.kinematics.eta(sout_10, xk_01, xd_01, p_) ...
  , sspan_01 ...
  , xk_01_0.eta ...
  , options ...
);
xk_01.eta = transpose(eta);

% Accelerations
[~, etadot] = odespec( ...
  @(s) cosseroots.ode.kinematics.etadot(sout_10, xk_01, xd_01, p_) ...
  , sspan_01 ...
  , xk_01_0.etadot ...
  , options ...
);
xk_01.etadot = transpose(etadot);



%% Backward Projection

% Calculate distal force F1 in body frame
F1 = transpose(adg(quat2tform(tform2quat(xk_01.g(:,end))))) * f1(:,1);

% Initialization of states on the backward abscissae
xk_10 = cosseroots.state.kinematics( ...
    flip(xk_01.g, 2) ...
  , flip(xk_01.eta, 2) ...
  , flip(xk_01.etadot, 2) ...
);
xf_10 = cosseroots.state.effort( ...
    zeros(6, nn) ...
  , zeros(nqe, nn) ...
);

% Initial state of backward efforts
xf_10_0 = cosseroots.state.effort( ...
    F1 ...
  , zeros(nqe, 1) ...
);

% Internal stresses
[~, lambda] = odespec( ...
    @(s) cosseroots.ode.kinematics.lambda(sout_10, xk_10, xd_10, xf_10, p_) ...
  , sspan_10 ...
  , xf_10_0.f ...
  , options ...
);
xf_10.f = transpose(lambda);

% Generalized internal strains
[~, qa] = odespec( ...
    @(s) cosseroots.ode.kinematics.qa(sout_10, xk_10, xd_10, xf_10, p_) ...
  , sspan_10 ...
  , xf_10_0.qa ...
  , options ...
);
xf_10.qa = transpose(qa);



%% Obtain Outputs

% Extract proximal forces and generalized strains
F0Qa = [ ...
  -xf_10.f(:,end) ; ...
  -xf_10.qa(:,end)  + ...
                    + rod.GeneralizedDampingMatrix   * xe.qdot + ...
                    + rod.GeneralizedStiffnessMatrix * xe.q ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
