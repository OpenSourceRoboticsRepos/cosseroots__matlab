function vy1 = forward(rod, t, k, q, vk, vq, options)%#codegen
%% FORWARD Calculate the variation of the forward projection
%
% FORWARD(ROD, T, K, Q, VK, VQ) calculates the variation of the backwards
% projection for a given distal state K, elastic coordinates state Q, the
% variation of kinematic quantities quantities VK, and of elastic coordinates
% VQ.
%
% FORWARD(ROD, T, K, Q, VK, VQ, OPTIONS) passes structure OPTIONS of additional
% solver options to the underlying spectral integrator.
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate forward kinematics.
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
%   OPTIONS                 Options structure compatible with `ODESPEC`.
%
% Outputs:
%
%   VY1                     19xV array of variation of solution at S = 1.0.
%
% See also:
%   ODESPEC ODESET COSSEROOTS.VARIATION.FORWARD
%   COSSEROOTS.VARIATION.RECONSTRUCTION
%   COSSEROOTS.VARIATION.INTEGRAL.FORWARD



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-29
% Changelog:
%   2022-08-29
%       * Fix H1 documentation
%   2022-08-12
%       * Fix incorrect setting of integration boundaries. Now, the values are
%       fixed at [ 0.0 , 1.0 ] for a forward reconstruction i.e., if `S` is
%       increasing, otherwise fixed to [ 1.0 , 0.0 ] if `S` is decreasing
%   20220-08-09
%       * Replace `TWISTUNIT` with `TWISTZERO`
%   2022-08-04
%       * Rename arguments XVK and XVE to VXK and VXE, respectively
%   2022-08-03
%       * Change number of columns of XVK and XVE. These now have to match and
%       they represent the number of variations that have been performed,
%       independent of where they come from
%   2022-07-26
%       * Change behavior of function: Now only returns one output which is the
%       result of the variation of the forward projection through the rod. To
%       obtain the variation at arbitrary points along the path, the user should
%       use `VARIATION.RECONSTRUCTION` with the appropriate arguments
%   2022-05-02
%       * Update function signature to accept new COSSEROOTS.STATE structures
%       make function interface cleaner
%   2022-04-22
%       * Initial release as adjusted copy of
%       `cosseroots.kinematics.spectral.forward`



%% Parse arguments

% FORWARD(ROD, T, K, Q, VK, VQ)
% FORWARD(ROD, T, K, Q, VK, VQ, OPTIONS)
narginchk(6, 7);

% FORWARD(___)
% VY1 = FORWARD(___)
nargoutchk(0, 1);

% FORWARD(ROD, T, K, Q, VK, VQ)
if nargin < 7 || isempty(options)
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
% Number of variations we deal with
nv = size(vk, 2);

% Path coordinate that goes out
sspan = [ 0.0 , 1.0 ];
sout  = flip(chebpts2(nn - 1, sspan), 2);

% Parameter structure
p_ = struct( ...
    'rod', rod ...
  , 'time', t ...
);



%% Strain and Variation of Strain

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

% State vector of variations of deformations
% 18 x V x N
vd_ = cat(1, vxi, vxidot, vxiddot);



%% Forward kinematics

% Initialize state of integration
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



%% Variation of Kinematics

% Initialization of state of variations
% 18 x V x N
vk_ = repmat(zeros(18, nv), [ 1 , 1 , nn ]);
% Initial value of integration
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



%% Make Outputs

% VY1 = FORWARD(___)
vy1 = vk_(:,:,end);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
