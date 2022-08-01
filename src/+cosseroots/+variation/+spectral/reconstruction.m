function vy = reconstruction(rod, t, xk, xe, xvk, xve, s, options)%#codegen
%% RECONSTRUCTION 
%
% VY = RECONSTRUCTION(ROD, T, XK, XE, XVK, XVE, S)
%
% VY = RECONSTRUCTION(ROD, T, XK, XE, XVK, XVE, S, OPTIONS)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate reconstruction
%                           kinematics.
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
%   XVK                     Kinematics variation structure with fields
%                             zeta    6x6 or 6x(6+E)
%                             eta     6x6 or 6x(6+E)
%                             etadot  6x6 or 6x(6+E)
%
%   XVE                     Joint state variation structure with fields
%                             q       ExE
%                             qdot    ExE
%                             qddot   ExE
% 
%   S                       1xN array of path coordinates at which to
%                           reconstruct the kinematic variations.
%
%   OPTIONS                 Options structure compatible with `ODESPEC`.
%
% Outputs:
%
%   VY                      18x(6+E)xN array of variation of each kinematics
%                           equation for all (6+E) variation variables at N
%                           samples along the path.
%
% See also:
%   ODESPEC ODESET COSSEROOTS.KINEMATICS.INTEGRAL.BACKWARD
%   COSSEROOTS.KINEMATICS.INTEGRAL.FORWARD



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-07-27
% Changelog:
%   2022-07-27
%       * Change behavior of function to reconstruct all kinematic quantities
%       along the path coordinate.
%   2022-05-02
%       * Update function signature to accept new COSSEROOTS.STATE structures
%       make function interface cleaner
%   2022-04-22
%       * Initial release as adjusted copy of
%       `cosseroots.kinematics.spectral.reconstruction`



%% Parse arguments

% RECONSTRUCTION(ROD, T, XK, XE, XVK, XVE, S)
% RECONSTRUCTION(ROD, T, XK, XE, XVK, XVE, S, OPTIONS)
narginchk(7, 8);

% RECONSTRUCTION(___)
% VY = RECONSTRUCTION(___)
nargoutchk(0, 1);

% RECONSTRUCTION(ROD, T, XK, XE, XVK, XVE, OPTIONS)
if nargin < 8 || isempty(options)
  options = struct();
end

% Ensure path coordinate is at least two values
if length(s) < 2
  error('COSSEROOTS:RECONSTRUCTION:InvalidSizeS', 'Invalid size for path vector `S`. Must be at least two elements but was %d.', numel(s));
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
% Number of state variations
nv = 6 + nqe;

% Path coordinate that goes out
sspan = s([ 1 , end ]);
sout  = flip(chebpts2(nn - 1, sspan), 2);

% Parameter structure
p_ = struct('rod', [], 'time', t);
p_.rod = rod;

% Pre-allocate memory for some empty matrices
z_6_nqe   = zeros(6, nqe);
z_6_nv_nn = zeros(6, nv, nn);



%% Strain and Variation of Strain

% Evaluate strains
[xi, xidot, xiddot] = cosseroots.kinematics.strains( ...
    p_.rod ...
  , sout ...
  , xe.q, xe.qdot, xe.qddot ...
);

% Build state of strain coordinates
% 6 x N
xd_ = cosseroots.state.deformation(xi, xidot, xiddot);

% Evaluate variation of strains
[vxi, vxidot, vxiddot] = cosseroots.variation.strain( ...
    p_.rod ...
  , sout ...
  , xe, xve ...
);

% State vector of variations of strains
% 6 x V x N
xvd_ = cosseroots.state.variation.deformation(vxi, vxidot, vxiddot);



%% Reconstruction kinematics

% Initialize state of integration
xk_ = cosseroots.state.kinematics( ...
    tformunit(nn) ...
  , twistunit(nn) ...
  , twistunit(nn) ...
);
% Initialize value of integration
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

% Twist velocities
[~, etadot] = odespec( ...
    @(s) cosseroots.ode.kinematics.etadot(sout, xk_, xd_, p_) ...
  , sspan ...
  , xk_0.etadot ...
  , options ...
);
xk_.etadot = transpose(etadot);



%% Variation of kinematics

% Initialize state of integration
% 6 x V x N
xvk_ = cosseroots.state.variation.kinematics( ...
    z_6_nv_nn ...
  , z_6_nv_nn ...
  , z_6_nv_nn ...
);

% Ensure the number of columns of the kinematic variations matches 6+E
if size(xvk.zeta, 2) == 6
  xvk.zeta   = [ xvk.zeta   , z_6_nqe ];
  xvk.eta    = [ xvk.eta    , z_6_nqe ];
  xvk.etadot = [ xvk.etadot , z_6_nqe ];
end

% Initial value of integration
xvk_0 = cosseroots.state.variation.kinematics( ...
    xvk.zeta ...
  , xvk.eta ...
  , xvk.etadot ...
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
  , xvk_0.zeta ...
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
  , xvk_0.eta ...
  , options ...
);
xvk_.eta = reshape(permute(veta, [2, 1]), 6, [], nn);

% Variation of twist velocities
[~, vetadot] = odespec( ...
    @(s) cosseroots.ode.variation.etadot( ...
        sout ...
      , xk_, xd_ ...
      , xvk_, xvd_ ...
      , p_ ...
    ) ...
  , sspan ...
  , xvk_0.etadot ...
  , options ...
);
xvk_.etadot = reshape(permute(vetadot, [2, 1]), 6, [], nn);



%% Make output

sol = struct();
sol.solver = 'odespec';
sol.extdata.odefun = { ...
    @cosseroots.ode.variation.zeta ...
  , @cosseroots.ode.variation.eta ...
  , @cosseroots.ode.variation.etadot ...
};
sol.extdata.options = options;
sol.extdata.varargin = {};

% Build output state vector
yout = flip(transpose(permute(reshape([ xvk_.zeta ; xvk_.eta ; xvk_.etadot ], [], 1, nn), [1, 3, 2])), 1);

% Finalize result
solver_output = odespec_finalize( ...
    sout ...
  , yout ...
  , sol ...
);

% VY = RECONSTRUCTION(___)
% Evaluate solution along the desired path coordinates
vy = reshape(deval(solver_output{1}, s), 18, 6 + nqe, numel(s));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
