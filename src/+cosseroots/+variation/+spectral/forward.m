function vy1 = forward(rod, t, xk, xe, xvk, xve, options)%#codegen
%% FORWARD Calculate the variation of the forward projection
%
% FORWARD(ROD, T, XK, XE, XVK, XVE) calculates the variation of the backwards
% projection for a given distal state XK, elastic coordinates state XE, the
% variation of kinematic quantities quantities XVK, and of elastic coordinates
% XVE.
%
% FORWARD(ROD, T, XK, XE, XVK, XVE, OPTIONS) passes structure OPTIONS of
% additional solver options to the underlying spectral integrator.
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate forward kinematics.
%
%   XK                      Kinematic structure with fields
%                             g       7x1 or 7xN
%                             eta     6x1 or 6xN
%                             etadot  6x1 or 6xN
%
%   XE                      Joint state structure with fields
%                             q       Ex1
%                             qd      Ex1
%                             qddot   Ex1
%
%   XVK                     Kinematics variation structure with fields
%                             zeta    6x1
%                             eta     6x1
%                             etadot  6x1
%
%   XVE                     Joint state variation structure with fields
%                             q       Ex1
%                             qdot    Ex1
%                             qddot   Ex1
%
%   OPTIONS                 Options structure compatible with `ODESPEC`.
%
% Outputs:
%
%   VY1                     19x(6+E) array of variation of solution at S = 1.0.
%
% See also:
%   ODESPEC ODESET COSSEROOTS.VARIATION.FORWARD
%   COSSEROOTS.VARIATION.RECONSTRUCTION
%   COSSEROOTS.VARIATION.INTEGRAL.FORWARD



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-07-26
% Changelog:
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
%       `cosseroots.kinematics.spectxve.qral.forward`



%% Parse arguments

% FORWARD(ROD, T, XK, XE, XVK, XVE)
% FORWARD(ROD, T, XK, XE, XVK, XVE, OPTIONS)
narginchk(6, 7);

% FORWARD(___)
% VY1 = FORWARD(___)
nargoutchk(0, 1);

% FORWARD(ROD, T, XK, XE, XVK, XVE)
if nargin < 7 || isempty(options)
  options = struct();
end



%% Algorithm

% Default options
defaultopt = struct( ...
    'Nodes', 31 ...
);

% Options for spectral integration
options = mergestructs(defaultopt, options);

% Number of nodes
nn = options.Nodes;
% Number of elastic coordinates of rod
nqe = rod.NQe;
% Number of state variations
nv = 6 + nqe;

% Path coordinate that goes out
sspan = [ 0.0 , 1.0 ];
sout = flip(chebpts2(nn - 1, sspan), 2);

% Parameter structure
p_ = struct('rod', [], 'time', t);
p_.rod = rod;

% Pre-allocate memory for some empty matrices
z_6_nqe   = zeros(6, nqe);
z_6_nv_nn = zeros(6, nv, nn);



%% Deformation and variation of deformation

% Evaluate strains
[xi, xidot, xiddot] = cosseroots.kinematics.strains( ...
    p_.rod ...
  , sout ...
  , xe.q, xe.qdot, xe.qddot ...
);

% Build state of deformation coordinates
% 6 x N
xd_ = cosseroots.state.deformation(xi, xidot, xiddot);

% Build state of variation of deformation coordinates
BPhi = pagemult(rod.B, cosseroots.basis(rod, sout));
vxi     = z_6_nv_nn;
vxidot  = z_6_nv_nn;
vxiddot = z_6_nv_nn;
    vxi(:,7:end,:) = pagemult(BPhi, xve.q);
 vxidot(:,7:end,:) = pagemult(BPhi, xve.qdot);
vxiddot(:,7:end,:) = pagemult(BPhi, xve.qddot);

% State vector of variations of deformations
% 18 x V x N
xvd_ = cosseroots.state.variation.deformation(vxi, vxidot, vxiddot);



%% Forward kinematics

% Initial state for integration
xk0 = cosseroots.state.kinematics( ...
    xk.g(:,1) ...
  , xk.eta(:,1) ...
  , xk.etadot(:,1) ...
);

% Initialize state of integration
xk_ = cosseroots.state.kinematics( ...
    tformunit(nn) ...
  , twistunit(nn) ...
  , twistunit(nn) ...
);

% Quaternion
[~, Q] = odespec( ...
    @(s) cosseroots.ode.kinematics.q(sout, xk_, xd_, p_) ...
  , sspan ...
  , tform2quat(xk0.g) ...
  , options ...
);
xk_.g(0 + [1,2,3,4],:) = quatnormalized(transpose(Q));

% Positions
[~, r] = odespec( ...
    @(s) cosseroots.ode.kinematics.r(sout, xk_, xd_, p_) ...
  , sspan ...
  , tform2trans(xk0.g) ...
  , options ...
);
xk_.g(4 + [1,2,3],:) = transpose(r);

% Twists
[~, eta] = odespec( ...
    @(s) cosseroots.ode.kinematics.eta(sout, xk_, xd_, p_) ...
  , sspan ...
  , xk0.eta ...
  , options ...
);
xk_.eta = transpose(eta);

% Accelerations
[~, etadot] = odespec( ...
    @(s) cosseroots.ode.kinematics.etadot(sout, xk_, xd_, p_) ...
  , sspan ...
  , xk0.etadot ...
  , options ...
);
xk_.etadot = transpose(etadot);



%% Variation of kinematics

% State vector of initial variations
xvk0 = cosseroots.state.variation.kinematics( ...
    [ xvk.zeta   , z_6_nqe ] ...
  , [ xvk.eta    , z_6_nqe ] ...
  , [ xvk.etadot , z_6_nqe ] ...
);

% Initialization of state of variations
% (18 + E) x V x N
xvk_ = cosseroots.state.variation.kinematics( ...
    z_6_nv_nn ...
  , z_6_nv_nn ...
  , z_6_nv_nn ...
);

% Variation of position
[~, vzeta] = odespec( ...
    @(s) cosseroots.ode.variation.zeta( ...
        sout ...
      , xk_, xd_ ...
      , xvk_, xvd_ ...
      , p_ ...
    ) ...
  , sspan ...
  , xvk0.zeta ...
  , options ...
);
xvk_.zeta = reshape(permute(vzeta, [2, 1]), 6, [], nn);

% Variation of twists
[~, veta] = odespec( ...
    @(s) cosseroots.ode.variation.eta( ...
        sout ...
      , xk_, xd_ ...
      , xvk_, xvd_ ...
      , p_ ...
    ) ...
  , sspan ...
  , xvk0.eta ...
  , options ...
);
xvk_.eta = reshape(permute(veta, [2, 1]), 6, [], nn);

% Variation of accelerations
[~, vetadot] = odespec( ...
    @(s) cosseroots.ode.variation.etadot( ...
        sout ...
      , xk_, xd_ ...
      , xvk_, xvd_ ...
      , p_ ...
    ) ...
  , sspan ...
  , xvk0.etadot ...
  , options ...
);
xvk_.etadot = reshape(permute(vetadot, [2, 1]), 6, [], nn);



%% Make Outputs

% VY1 = FORWARD(___)
vy1 = [ ...
  xvk_.zeta(:,:,end) ; ...
  xvk_.eta(:,:,end) ; ...
  xvk_.etadot(:,:,end) ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
