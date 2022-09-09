function [F0, Qa, vF0, vQa] = tidm(rod, t, k, q, f1, vk, vq, vf1, options)%#codegen
%% TIDM Tangent inverse dynamics model for spectral kinematics
%
% [F0, QA, VF0, VQA] = TIDM(ROD, T, K, Q, F1, VK, VQ, VF1)
%
% [F0, QA, VF0, VQA] = TIDM(ROD, T, K, Q, F1, VK, VQ, VF1, OPTIONS)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate TIDM.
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
%   VK                      Kinematic variation state structure with fields
%                             zeta    6xV
%                             eta     6xV
%                             etadot  6xV
%
%   VQ                      Joint state variation structure with fields
%                             q       ExV
%                             qdot    ExV
%                             qddot   ExV
%
%   VF1                     6xV vector of variation of distal force in world
%                           frame.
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
%   VF0                     6xV array of variation of actuation forces at
%                           proximal cross section s == 0.
%
%   VQA                     QxV array of variation of internal actuation forces
%                           at s == 0.
%
% See also:
%   COSSEROOTS.DYNAMICS.SPECTRAL.IDM COSSEROOTS.DYNAMICS.IDM
%   COSSEROOTS.KINEMATICS.FORWARD COSSEROOTS.KINEMATICS.BACKWARD ODESPEC



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-09
% Changelog:
%   20220-08-09
%       * Replace `TWISTUNIT` with `TWISTZERO`
%   2022-08-05
%       * Remove use of `COSSEROOTS.VARIATION.FORCE` and replace it with
%       explicit line of code
%       * Better code organization
%   2022-08-04
%       * Add argument VF1 representing the absolute variation of the distal
%       force in world coordinates
%       * Move argument F1 after state structures and before variations to keep
%       alike variables together
%       * Fix H1 documentation
%       * Rename arguments XVK and XVE to VXK and VXE, respectively
%   2022-08-03
%       * Update H1 to match new definition of variation XVK and XVE
%   2022-07-25
%       * Change argument `F1` to be expected given in world frame
%   2022-05-02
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
%   2022-02-25
%       * Update internal variables of previous and current homogeneous
%       transformation as well as their incremental change in between
%   2022-02-22
%       * Expect distal force F1 to be given in world frame
%   2022-02-18
%       * Performance improvements by removing unneeded data
%   2022-02-16
%       * Fix Jacobian dimensions
%   2022-02-14
%       * Replace homogeneous transformation matrices by their parameter vector.
%       This now makes use of `htp*` instead of `tform*` functions
%       * Remove normalization of quaternions
%   2022-02-08
%       * Initial release
% Todo:
%   * Check if we can actually merge all `ODE_DEL_*` and `ODE_DEL_*_2` functions
%   * Out sorce all `ODE_DEL_*` functions



%% Parse Arguments

% TIDM(ROD, T, X, Q, F1, VK, VQ, VF1)
% TIDM(ROD, T, K, Q, F1, VK, VQ, VF1, OPTIONS)
narginchk(8, 9);

% [F0, QA, VF0, VQA] = TIDM(___)
nargoutchk(4, 4);

% TIDM(ROD, T, K, Q, F1, VK, VQ, VF1)
if nargin < 9 || isempty(options)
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
% Number of elastic coordinates of rod
nq = rod.NQ;
% Number of state variations
nv = size(vk, 2);

% Path coordinates for forward and backward integration
sspan_01 = [ 0.0 , 1.0 ];
sspan_10 = [ 1.0 , 0.0 ];
sout_01 = flip(chebpts2(nn - 1, sspan_01), 2);
sout_10 = flip(chebpts2(nn - 1, sspan_10), 2);

% Parameter structure
p_ = struct('rod', [], 'time', t);
p_.rod = rod;

% Pre-allocate memory for some empty matrices
z_6_nv_nn = zeros(6, nv, nn);



%% Deformation and Variation of Deformation

% Evaluate strains
[xi, xidot, xiddot] = cosseroots.kinematics.strains( ...
    p_.rod ...
  , sout_01 ...
  , j2q(q), j2qdot(q), j2qddot(q) ...
);

% Build state of deformation coordinates
% 6 x N
d_01 = makestate('deformation', xi, xidot, xiddot);
d_10 = flip(d_01, 2);

% Evaluate variation of strains
[vxi, vxidot, vxiddot] = cosseroots.variation.strain( ...
    p_.rod ...
  , sout_01 ...
  , q, vq ...
);

% State vector of variations of deformations
% 6 x V x N
vd_01 = makestate('DeformationVariation', vxi, vxidot, vxiddot);
vd_10 = flip(vd_01, 3);



%% Forward Projection

% Initialization of states on the forward abscissae
k_01 = makestate('kinematics', tformunit(nn), twistzero(nn), twistzero(nn));
% Initial values of states on the forward abscissae
k_01_0 = hslice(k, 2, 1);

% Quaternion
[~, Q] = odespec( ...
    @(s) cosseroots.ode.kinematics.q( ...
        sout_01 ...
      , k_01, d_01 ...
      , p_ ...
    ) ...
  , sspan_01 ...
  , tform2quat(k2tform(k_01_0)) ...
  , options ...
);
k_01( 0 + [1,2,3,4],:) = quatnormalized(transpose(Q));

% Positions
[~, r] = odespec( ...
    @(s) cosseroots.ode.kinematics.r( ...
        sout_01 ...
      , k_01, d_01 ...
      , p_ ...
    ) ...
  , sspan_01 ...
  , tform2trans(k2tform(k_01_0)) ...
  , options ...
);
k_01( 4 + [1,2,3],:) = transpose(r);

% Twists
[~, eta] = odespec( ...
  @(s) cosseroots.ode.kinematics.eta( ...
        sout_01 ...
      , k_01, d_01 ...
      , p_ ...
    ) ...
  , sspan_01 ...
  , k2eta(k_01_0) ...
  , options ...
);
k_01( 7 + [1,2,3,4,5,6],:) = transpose(eta);

% Accelerations
[~, etadot] = odespec( ...
  @(s) cosseroots.ode.kinematics.etadot( ...
        sout_01 ...
      , k_01, d_01 ...
      , p_ ...
    ) ...
  , sspan_01 ...
  , k2etadot(k_01_0) ...
  , options ...
);
k_01(13 + [1,2,3,4,5,6],:) = transpose(etadot);



%% Backward Projection

% Calculate distal force F1 in body frame
F1 = transpose(adg(quat2tform(tform2quat(k2tform(k_01(:,end)))))) * f1(:,1);

% State of backward kinematics and of backward efforts
k_10 = flip(k_01, 2);
e_10 = makestate('effort', zeros(6, nn), zeros(nq, nn));

% Initial state of backward efforts
e_10_0 = makestate('effort', F1, zeros(nq, 1));

% Stresses
[~, lambda] = odespec( ...
  @(s) cosseroots.ode.kinematics.lambda( ...
        sout_10 ...
      , k_10, d_10, e_10 ...
      , p_ ...
    ) ...
  , sspan_10 ...
  , e2f(e_10_0) ...
  , options ...
);
e_10(0 + [1,2,3,4,5,6],:) = transpose(lambda);

% Generalized internal strains
[~, qa] = odespec( ...
  @(s) cosseroots.ode.kinematics.qa( ...
        sout_10 ...
      , k_10, d_10, e_10 ...
      , p_ ...
    ) ...
  , sspan_10 ...
  , e2qa(e_10_0) ...
  , options ...
);
e_10(6 + (1:nq),:) = transpose(qa);



%% Variation of Forward Projection

% Initialization of state of variations
% 6 x V x N
vk_01 = makestate('KinematicsVariation', z_6_nv_nn, z_6_nv_nn, z_6_nv_nn);

% State vector of initial variations
vk_01_0 = hslice(vk, 3, 1);

% Variation of position
[~, vzeta] = odespec( ...
    @(s) cosseroots.ode.variation.zeta( ...
        sout_01 ...
      , k_01, d_01 ...
      , vk_01, vd_01 ...
      , p_ ...
    ) ...
  , sspan_01 ...
  , vk2zeta(vk_01_0) ...
  , options ...
);
vk_01( 0 + [1,2,3,4,5,6],:,:) = reshape(permute(vzeta, [2, 1]), 6, [], nn);

% Variation of twists
[~, veta] = odespec( ...
    @(s) cosseroots.ode.variation.eta( ...
        sout_01 ...
      , k_01, d_01 ...
      , vk_01, vd_01 ...
      , p_ ...
    ) ...
  , sspan_01 ...
  , vk2eta(vk_01_0) ...
  , options ...
);
vk_01( 6 + [1,2,3,4,5,6],:,:) = reshape(permute(veta, [2, 1]), 6, [], nn);

% Variation of accelerations
[~, vetadot] = odespec( ...
    @(s) cosseroots.ode.variation.etadot( ...
        sout_01 ...
      , k_01, d_01 ...
      , vk_01, vd_01 ...
      , p_ ...
    ) ...
  , sspan_01 ...
  , vk2etadot(vk_01_0) ...
  , options ...
);
vk_01(12 + [1,2,3,4,5,6],:,:) = reshape(permute(vetadot, [2, 1]), 6, [], nn);



%% Variation of Backward Projection

% More readable access to variables of distal transformation and variation of
% distal transformation
g_      = quat2tform(tform2quat(k2tform(k_01(:,end))));
vkzeta_ = ang2twist(twist2ang(vk2zeta(vk_01(:,:,end))));

% Transform global force into local frame as well as its global variation
 F1 = permute(adg(g_), [2, 1, 3]) *  f1;
vF1 = permute(adg(g_), [2, 1, 3]) * vf1;

% Calculate variation of distal force F1 in body frame and add transformation of
% explicit variation into local frame
vF1_0 = -adaty(F1) * vkzeta_ + vF1;

% State of backward projection
vk_10 = flip(vk_01, 3);
ve_10 = makestate('EffortVariation', zeros(6,   nv, nn), zeros(nq, nv, nn));

% Initial state of backward projection
ve_10_0 = makestate('EffortVariation', vF1_0, zeros(nq, nv));

% Variation of stresses
[~, vlambda] = odespec( ...
    @(s) cosseroots.ode.variation.lambda( ...
        sout_10 ...
      , k_10, d_10, e_10 ...
      , vk_10, vd_10, ve_10 ...
      , p_ ...
    ) ...
  , sspan_10 ...
  , ve2f(ve_10_0) ...
  , options ...
);
ve_10(0 + [1,2,3,4,5,6],:,:) = reshape(permute(vlambda, [2, 1]), 6, [], nn);

% Variation of generalized internal strains
[~, vqa] = odespec( ...
    @(s) cosseroots.ode.variation.qa( ...
        sout_10 ...
      , k_10, d_10, e_10 ...
      , vk_10, vd_10, ve_10 ...
      , p_ ...
    ) ...
  , sspan_10 ...
  , ve2qa(ve_10_0) ...
  , options ...
);
ve_10(6 + (1:nq),:,:) = reshape(permute(vqa, [2, 1]), nq, [], nn);



%% Obtain Outputs

% Proximal force
F0 = -e_10(1:6,end);
% Internal actuation forces
Qa = -e_10(7:end,end) + ...
                      + rod.GeneralizedDampingMatrix   * j2qdot(q) + ...
                      + rod.GeneralizedStiffnessMatrix * j2q(q) ; ...

% Variation of proximal forces
vF0 = -ve_10(1:6,:,end);
% Variation of internal actuation
vQa = -ve_10(6 + (1:nq),:,end)  + ...
                                + rod.GeneralizedDampingMatrix   * vj2qdot(vq) + ...
                                + rod.GeneralizedStiffnessMatrix * vj2q(vq) ; ...


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
