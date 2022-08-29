function vy1 = forward(rod, t, xk, xe, vxk, vxe, options)%#codegen
%% FORWARD Calculate the variation of the forward projection
%
% FORWARD(ROD, T, XK, XE, VXK, VXE) calculates the variation of the backwards
% projection for a given distal state XK, elastic coordinates state XE, the
% variation of kinematic quantities quantities VXK, and of elastic coordinates
% VXE.
%
% FORWARD(ROD, T, XK, XE, VXK, VXE, OPTIONS) passes structure OPTIONS of
% additional solver options to the underlying spectral integrator.
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate forward kinematics.
%
%   XK                      Kinematic structure with fields
%                             g       7x1
%                             eta     6x1
%                             etadot  6x1
%
%   XE                      Joint state structure with fields
%                             q       Ex1
%                             qd      Ex1
%                             qddot   Ex1
%
%   VXK                     Kinematics variation structure with fields
%                             zeta    6xV
%                             eta     6xV
%                             etadot  6xV
%
%   VXE                     Joint state variation structure with fields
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

% FORWARD(ROD, T, XK, XE, VXK, VXE)
% FORWARD(ROD, T, XK, XE, VXK, VXE, OPTIONS)
narginchk(6, 7);

% FORWARD(___)
% VY1 = FORWARD(___)
nargoutchk(0, 1);

% FORWARD(ROD, T, XK, XE, VXK, VXE)
if nargin < 7 || isempty(options)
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
nqe = rod.NQe;
% Number of variations we deal with
nv = size(vxk.zeta, 2);

% Path coordinate that goes out
sspan = [ 0.0 , 1.0 ];
sout  = flip(chebpts2(nn - 1, sspan), 2);

% Parameter structure
p_ = struct('rod', [], 'time', t);
p_.rod = rod;

% Pre-allocate memory for some empty matrices
z_6_nv_nn = zeros(6, nv, nn);



%% Strain and Variation of Strain

% Evaluate strains
[xi, xidot, xiddot] = cosseroots.kinematics.strains( ...
    p_.rod ...
  , sout ...
  , xe.q, xe.qdot, xe.qddot ...
);

% Build state of deformation coordinates
% 6 x N
xd_ = cosseroots.state.deformation(xi, xidot, xiddot);

% Evaluate variation of strains
[vxi, vxidot, vxiddot] = cosseroots.variation.strain( ...
    p_.rod ...
  , sout ...
  , xe, vxe ...
);

% State vector of variations of deformations
% 6 x V x N
vxd_ = cosseroots.state.variation.deformation(vxi, vxidot, vxiddot);



%% Forward kinematics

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



%% Variation of Kinematics

% Initialization of state of variations
% 6 x V x N
vxk_ = cosseroots.state.variation.kinematics( ...
    z_6_nv_nn ...
  , z_6_nv_nn ...
  , z_6_nv_nn ...
);
% Initial value of integration
vxk_0 = cosseroots.state.variation.kinematics( ...
    vxk.zeta ...
  , vxk.eta ...
  , vxk.etadot ...
);

% Variation of position
[~, vzeta] = odespec( ...
    @(s) cosseroots.ode.variation.zeta( ...
        sout ...
      , xk_, xd_ ...
      , vxk_, vxd_ ...
      , p_ ...
    ) ...
  , sspan ...
  , vxk_0.zeta ...
  , options ...
);
vxk_.zeta = reshape(permute(vzeta, [2, 1]), 6, [], nn);

% Variation of twists
[~, veta] = odespec( ...
    @(s) cosseroots.ode.variation.eta( ...
        sout ...
      , xk_, xd_ ...
      , vxk_, vxd_ ...
      , p_ ...
    ) ...
  , sspan ...
  , vxk_0.eta ...
  , options ...
);
vxk_.eta = reshape(permute(veta, [2, 1]), 6, [], nn);

% Variation of accelerations
[~, vetadot] = odespec( ...
    @(s) cosseroots.ode.variation.etadot( ...
        sout ...
      , xk_, xd_ ...
      , vxk_, vxd_ ...
      , p_ ...
    ) ...
  , sspan ...
  , vxk_0.etadot ...
  , options ...
);
vxk_.etadot = reshape(permute(vetadot, [2, 1]), 6, [], nn);



%% Make Outputs

% VY1 = FORWARD(___)
vy1 = [ ...
  vxk_.zeta(:,:,end) ; ...
  vxk_.eta(:,:,end) ; ...
  vxk_.etadot(:,:,end) ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
