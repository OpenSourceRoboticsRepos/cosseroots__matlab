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

% Make sure state inputs are the correct format
 k = raw(RigidBodyState.cast(k));
vk = raw(KinematicState.cast(vk, 'split', [ 6 , 6 , 6 ]));
 q = raw(fill(JointState(rod), q));
vq = raw(fill(JointState(rod), vq));



%% Algorithm

% Options for spectral integration
specopts = struct( ...
    'Nodes'     , 31 ...
  , 'SkipChecks', true ...
) * options;

% Number of nodes
nn = specopts.Nodes;
% Number of elastic coordinates of rod
nq = rod.NQ;
% Number of states variation
nv = size(vk, 2);

% Path coordinate that goes out
sspan = [ 1.0 , 0.0 ];
sout = flip(chebpts2(nn - 1, sspan), 2);

% Parameter structure
p_ = struct( ...
    'rod', rod ...
  , 'time', t ...
);



%% Deformation and Variation of Deformation

% Evaluate strains
[xi, xidot, xiddot] = cosseroots.kinematics.strain( ...
    rod ...
  , sout ...
  , q ...
);

% Build state of deformation coordinates
% 18 x N
d_ = cat(1, xi, xidot, xiddot);

% Evaluate variation of strains
[vxi, vxidot, vxiddot] = cosseroots.variation.strain( ...
    rod ...
  , sout ...
  , q, vq ...
);

% Build state structure of deformation variation
% 18 x V x N
vd_ = cat(1, vxi, vxidot, vxiddot);


%% Kinematics

% State structure
k_ = repmat(cat(1, tformzero(), twistzero(), twistzero()), [ 1 , nn ]);

% Initial value of integration
k_0 = k(:,1);

% Quaternion
[~, Q] = odespec( ...
    @(s) cosseroots.ode.kinematics.q(sout, k_, d_, p_) ...
  , sspan ...
  , tform2quat(state2pos(k_0)) ...
  , specopts ...
);
k_(1:4,:) = transpose(Q);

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

% State structure
e_ = repmat(zeros(6 + nq, 1), [ 1 , nn ]);
% Initial value of intergration
e_0 = cat(1, F1(:,1), zeros(nq, 1));

% Stresses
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



%% Variation of Kinematics

% State structure of variation
vk_ = repmat(zeros(18, nv), [ 1 , 1 , nn ]);

% Initial value of variation of kinematics
vk_0 = vk(:,:,1);

% Variation of position
[~, vzeta] = odespec( ...
    @(s) cosseroots.ode.variation.zeta( ...
        sout ...
      , k_, d_ ...
      , vk_, vd_ ...
      , p_ ...
    ) ...
  , sspan ...
  , state2pos(vk_0) ...
  , specopts ...
);
vk_(1:6,:,:) = reshape(permute(vzeta, [2, 1]), 6, [], nn);

% Variation of twists
[~, veta] = odespec( ...
    @(s) cosseroots.ode.variation.eta( ...
        sout ...
      , k_, d_ ...
      , vk_, vd_ ...
      , p_ ...
    ) ...
  , sspan ...
  , state2vel(vk_0) ...
  , specopts ...
);
vk_(7:12,:,:) = reshape(permute(veta, [2, 1]), 6, [], nn);

% Variation of accelerations
[~, vetadot] = odespec( ...
    @(s) cosseroots.ode.variation.etadot( ...
        sout ...
      , k_, d_ ...
      , vk_, vd_ ...
      , p_ ...
    ) ...
  , sspan ...
  , state2acc(vk_0) ...
  , specopts ...
);
vk_(13:18,:,:) = reshape(permute(vetadot, [2, 1]), 6, [], nn);



%% Variation of Forces/Acutation

% Initial value of variation of backward efforts
ve_0 = cat(1, vF1, zeros(nq, nv));

% State of variation of backward projection
ve_ = repmat(zeros(6 + nq, nv), [ 1 , 1 , nn ]);

% Variation of stresses
[~, vlambda] = odespec( ...
    @(s) cosseroots.ode.variation.lambda( ...
        sout ...
      , k_, d_, e_ ...
      , vk_, vd_, ve_ ...
      , p_ ...
    ) ...
  , sspan ...
  , force2inertial(ve_0) ...
  , specopts ...
);
ve_(1:6,:,:) = reshape(permute(vlambda, [2, 1]), 6, [], nn);

% Variation of generalized internal strains
[~, vqa] = odespec( ...
    @(s) cosseroots.ode.variation.qa( ...
        sout ...
      , k_, d_, e_ ...
      , vk_, vd_, ve_ ...
      , p_ ...
    ) ...
  , sspan ...
  , force2actuation(ve_0) ...
  , specopts ...
);
ve_(7:end,:,:) = reshape(permute(vqa, [2, 1]), nq, [], nn);



%% Make Outputs

vF0 = -ve_(1:6,:,end);
vQa = -ve_(7:end,:,end) + ...
                        + rod.GeneralizedDampingMatrix   * state2vel(vq) + ...
                        + rod.GeneralizedStiffnessMatrix * state2pos(vq) ; ...


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
