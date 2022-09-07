function [vF0, vQa] = backward(rod, t, k, q, F1, vk, vq, vF1, options)%#codegen
%% BACKWARD Calculate the variation of the backwards projection
%
% [VF0, VQA] = BACKWARD(ROD, T, K, Q, F1, VK, VQ, VF1) calculates the variation
% of the backwards projection for a given distal state K, elastic coordinates
% state Q, the variation of kinematic quantities quantities VK, and of elastic
% coordinates VQ, as well as distal force F1 in body frame.
%
% [VF0, VQA] = BACKWARD(ROD, T, K, Q, F1, VK, VQ, VF1, OPTIONS) passes structure
% OPTIONS of additional solver options to the underlying spectral integrator.
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate backwards
%                           kinematics.
%
%   K                       Kinematic structure with fields
%                             g       7x1
%                             eta     6x1
%                             etadot  6x1
%
%   Q                       Joint state structure with fields
%                             q       Ex1
%                             qd      Ex1
%                             qddot   Ex1
%
%   F1                      6x1 vector of distal force in distal body frame.
%
%   VK                      Kinematics variation structure with fields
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
%   OPTIONS                 Options structure compatible with `ODESPEC`.
%
% Outputs:
%
%   VF0                     6xV array of variation of actuation forces at
%                           proximal cross section s == 0.
%
%   VQA                     QxV array of variation of internal actuation forces
%                           at s == 0.
%
% See also:
%   ODESPEC ODESET COSSEROOTS.VARIATION.BACKWARD
%   COSSEROOTS.VARIATION.RECONSTRUCTION
%   COSSEROOTS.VARIATION.INTEGRAL.BACKWARD



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-09
% Changelog:
%   20220-08-09
%       * Replace `TWISTUNIT` with `TWISTZERO`
%   2022-08-04
%       * Add argument VF1 representing the absolute variation of the distal
%       force in distal body coordinates
%       * Move argument F1 after state structures and before variations to keep
%       alike variables together
%       * Rename arguments XVK and XVE to VXK and VXE, respectively
%   2022-08-03
%       * Fix sign of return value
%       * Update H1 to match new definition of variation XVK and XVE
%   2022-07-27
%       * Fix to dimensions of XVK now being 6x(6+E) for all variables. This is
%       due to the fact that we need to have the full variation of the kinematic
%       properties wrt both the rigid coordinates and the elastic coordinates
%   2022-07-26
%       * Change behavior of function: Now only returns one output which is the
%       result of the variation of the backward projection through the rod. To
%       obtain the variation at arbitrary points along the path, the user should
%       use `VARIATION.RECONSTRUCTION` with the appropriate arguments
%       * Fix incorrect use of deprecated state structures and replace them by
%       `COSSEROOTS.STATE.{EFFORT,KINEMATICS}` respectively
%       `COSSEROOTS.STATE.VARIATION.{EFFORT,KINEMATICS}`
%       * Fix H1 documentation
%       * Fix incorrect narginchk
%   2022-05-02
%       * Update function signature to accept new COSSEROOTS.STATE structures
%       make function interface cleaner
%   2022-04-22
%       * Initial release as adjusted copy of
%       `cosseroots.kinematics.spectral.backward`



%% Parse arguments

% BACKWARD(ROD, T, K, Q, F1, VK, VQ, VF1)
% BACKWARD(ROD, T, K, Q, F1, VK, VQ, VF1, OPTIONS)
narginchk(8, 9);

% BACKWARD(___)
% [VF0, VQA] = BACKWARD(___)
nargoutchk(2, 2);

% BACKWARD(ROD, T, K, Q, F1, VK, VQ, VF1)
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
% Number of states variation
nv = size(vk, 2);

% Path coordinate that goes out
sspan = [ 1.0 , 0.0 ];
sout = flip(chebpts2(nn - 1, sspan), 2);

% Parameter structure
p_ = struct('rod', [], 'time', t);
p_.rod = rod;

% Pre-allocate memory for some empty matrices
z_6_nv_nn  = zeros(6, nv, nn);
z_nq_nv_nn = zeros(nq, nv, nn);
z_nq_nv    = z_nq_nv_nn(:,:,1);



%% Deformation and Variation of Deformation

% Evaluate strains
[xi, xidot, xiddot] = cosseroots.kinematics.strains( ...
    p_.rod ...
  , sout ...
  , j2q(q), j2qdot(q), j2qddot(q) ...
);

% Build state of deformation coordinates
% 6 x N
d_ = makestate('deformation', xi, xidot, xiddot);

% Evaluate variation of strains
[vxi, vxidot, vxiddot] = cosseroots.variation.strain( ...
    p_.rod ...
  , sout ...
  , q, vq ...
);

% Build state structure of deformation variation
% 6 x V x N
vd_ = makestate('DeformationVariation', vxi, vxidot, vxiddot);



%% Kinematics

% State structure
k_ = repmat(makestate('kinematics'), [ 1 , nn ]);

% Initial value of integration
k_0 = hslice(k, 2, 1);

% Quaternion
[~, Q] = odespec( ...
    @(s) cosseroots.ode.kinematics.q(sout, k_, d_, p_) ...
  , sspan ...
  , tform2quat(k2tform(k_0)) ...
  , options ...
);
k_( 0 + [1,2,3,4],:) = transpose(Q);

% Positions
[~, r] = odespec( ...
    @(s) cosseroots.ode.kinematics.r(sout, k_, d_, p_) ...
  , sspan ...
  , tform2trans(k2tform(k_0)) ...
  , options ...
);
k_( 4 + [1,2,3],:) = transpose(r);

% Twists
[~, eta] = odespec( ...
    @(s) cosseroots.ode.kinematics.eta(sout, k_, d_, p_) ...
  , sspan ...
  , k2eta(k_0) ...
  , options ...
);
k_( 7 + [1,2,3,4,5,6],:) = transpose(eta);

% Accelerations
[~, etadot] = odespec( ...
    @(s) cosseroots.ode.kinematics.etadot(sout, k_, d_, p_) ...
  , sspan ...
  , k2etadot(k_0) ...
  , options ...
);
k_(13 + [1,2,3,4,5,6],:) = transpose(etadot);



%% Forces/actuation

% State structure
e_ = repmat(makestate('effort', zeros(6, 1), zeros(nq, 1)), [ 1 , nn ]);
% Initial value of intergration
e_0 = makestate('effort', F1(:,1), zeros(nq, 1));

% Stresses
[~, lambda] = odespec( ...
    @(s) cosseroots.ode.kinematics.lambda(sout, k_, d_, e_, p_) ...
  , sspan ...
  , e2f(e_0) ...
  , options ...
);
e_(0 + [1,2,3,4,5,6],:) = transpose(lambda);

% Generalized internal strains
[~, qa] = odespec( ...
    @(s) cosseroots.ode.kinematics.qa(sout, k_, d_, e_, p_) ...
  , sspan ...
  , e2qa(e_0) ...
  , options ...
);
e_(6 + (1:nq),:) = transpose(qa);



%% Variation of Kinematics

% State structure of variation
vk_ = repmat(makestate('KinematicsVariation', zeros(6, nv)), [ 1 , 1 , nn ]);

% Initial value of variation of kinematics
vk_0 = hslice(vk, 3, 1);

% Variation of position
[~, vzeta] = odespec( ...
    @(s) cosseroots.ode.variation.zeta( ...
        sout ...
      , k_, d_ ...
      , vk_, vd_ ...
      , p_ ...
    ) ...
  , sspan ...
  , vk2zeta(vk_0) ...
  , options ...
);
vk_( 0 + [1,2,3,4,5,6],:,:) = reshape(permute(vzeta, [2, 1]), 6, [], nn);

% Variation of twists
[~, veta] = odespec( ...
    @(s) cosseroots.ode.variation.eta( ...
        sout ...
      , k_, d_ ...
      , vk_, vd_ ...
      , p_ ...
    ) ...
  , sspan ...
  , vk2eta(vk_0) ...
  , options ...
);
vk_( 6 + [1,2,3,4,5,6],:,:) = reshape(permute(veta, [2, 1]), 6, [], nn);

% Variation of accelerations
[~, vetadot] = odespec( ...
    @(s) cosseroots.ode.variation.etadot( ...
        sout ...
      , k_, d_ ...
      , vk_, vd_ ...
      , p_ ...
    ) ...
  , sspan ...
  , vk2etadot(vk_0) ...
  , options ...
);
vk_(12 + [1,2,3,4,5,6],:,:) = reshape(permute(vetadot, [2, 1]), 6, [], nn);



%% Variation of Forces/Acutation

% Initial value of variation of backward efforts
ve_0 = makestate('EffortVariation', vF1, z_nq_nv);

% State of variation of backward projection
ve_ = repmat(makestate('EffortVariation', zeros(6, nv), zeros(nq, nv)), [ 1 , 1 , nn ]);

% Variation of stresses
[~, vlambda] = odespec( ...
    @(s) cosseroots.ode.variation.lambda( ...
        sout ...
      , k_, d_, e_ ...
      , vk_, vd_, ve_ ...
      , p_ ...
    ) ...
  , sspan ...
  , ve2f(ve_0) ...
  , options ...
);
ve_(0 + [1,2,3,4,5,6],:,:) = reshape(permute(vlambda, [2, 1]), 6, [], nn);

% Variation of generalized internal strains
[~, vqa] = odespec( ...
    @(s) cosseroots.ode.variation.qa( ...
        sout ...
      , k_, d_, e_ ...
      , vk_, vd_, ve_ ...
      , p_ ...
    ) ...
  , sspan ...
  , ve2qa(ve_0) ...
  , options ...
);
ve_(6 + (1:nq),:,:) = reshape(permute(vqa, [2, 1]), nq, [], nn);



%% Make Outputs

vF0 = -ve_(1:6,:,end);
vQa = -ve_(7:end,:,end) + ...
                        + rod.GeneralizedDampingMatrix   * vj2qdot(vq) + ...
                        + rod.GeneralizedStiffnessMatrix * vj2q(vq) ; ...


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
