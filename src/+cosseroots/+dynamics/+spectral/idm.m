function F0Qa = idm(rod, t, g0, qe, eta0, qedot, eta0dot, qeddot, F1, options)%#codegen
%% IDM Inverse dynamics model for spectral kinematics
%
% F0QA = IDM(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F1, OPTIONS)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate IDM.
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
%   F1                      6x1 vector of distal force in world frame.
%
% Outputs:
%
%   F0                      6x1 vector of proximal external forces.
%
%   QA                      Ex1 vector of generalized internal stresses.
%
% See also:
%   COSSEROOTS.KINEMATICS.FORWARD COSSEROOTS.KINEMATICS.BACKWARD



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-14
% Changelog:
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



%% Parse arguments

% IDM(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F1, OPTIONS)
narginchk(10, 10);

% IDM(___)
% F0QA = IDM(___)
nargoutchk(0, 1);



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

% Convert transformation of rod basis into rotation matrix and into position
Q0 = tform2quat(g0);
r0 = tform2trans(g0);
R0 = tform2rotm(g0);

% Initialize arrays
Q = zeros(4, nn);
r = zeros(3, nn);
eta = zeros(6, nn);
etadot = zeros(6, nn);
lambda = zeros(6, nn);
qa = zeros(rod.NQe, nn);



%% Forward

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



%% Backward

% Flip order of all previously calculated values as they are on the forward
% abscissae. Flipping their columns reverses their order onto the backward
% absicssae
sout   = flip(sout, 2);
Q      = flip(Q, 2);
r      = flip(r, 2);
xi     = flip(xi, 2);
eta    = flip(eta, 2);
xidot  = flip(xidot, 2);
etadot = flip(etadot, 2);
xiddot = flip(xiddot, 2);

% Internal stresses
[~, lambda] = odespec( ...
    @(s) cosseroots.ode.kinematics.lambda(rod, t, sout, Q, r, xi, eta, xidot, etadot, xiddot, lambda) ...
  , [ 1.0 , 0.0 ] ...
  ... % @TODO Change F1 to be a callback of form F1(T, G1, ETA1)
  , transpose(adg(quat2tform(Q(:,end)))) * F1 ...
  , options ...
);
lambda = transpose(lambda);

% Generalized internal strains
[~, qa] = odespec( ...
    @(s) cosseroots.ode.kinematics.qa(rod, t, sout, Q, r, xi, eta, xidot, etadot, xiddot, lambda, qa) ...
  , [ 1.0 , 0.0 ] ...
  , qa(:,end) ...
  , options ...
);
qa = transpose(qa);

% Extract proximal forces and generalized strains
F0 = lambda(:,end);
Qa0 = qa(:,end);

% F0 = -F0;
% Qa = -Qa; % TODO: stable but incorrect
% Qa = +Qa; % TODO: unstable but correct
F0Qa = [ ...
  -F0 ; ...
  -Qa0 ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
