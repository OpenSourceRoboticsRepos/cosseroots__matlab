function varargout = forward(rod, t, xk, xe, xvk, xve, options)%#codegen
%% FORWARD 
%
% FORWARD(ROD, T, XK, XE, XVK, XVE)
%
% FORWARD(ROD, T, XK, XE, XVK, XVE, OPTIONS)
%
% Note:
%
% If XK has the same column count as the nodes count, then it is assumed the
% solution of a spectral integration of the forward kinematics.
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
%   S                       Nx1 array of path coordinates.
%
%   Y                       Nx19 array of rod's state.
%
%   SOL                     Solution structure that can be used with DEVAL to
%                           evaluate the state at intermediate points on the
%                           integrating interval.
%
% See also:



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-05-02
% Changelog:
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
% SOL = FORWARD(___)
% [T, Y] = FORWARD(___)
nargoutchk(0, 2);

% FORWARD(ROD, T, XK, XE, XVK, XVE)
if nargin < 7 || isempty(options)
  options = struct();
end

% SOL = FORWARD(___)
output_sol = nargout <= 1;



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



%% Create output

sol = [];
if output_sol
  sol = struct();
  sol.solver = 'odespec';
  sol.extdata.odefun = { ...
      @cosseroots.ode.variation.zeta ...
    , @cosseroots.ode.variation.eta ...
    , @cosseroots.ode.variation.etadot ...
  };
  sol.extdata.options = options;
  sol.extdata.varargin = {};

end

% Build output state vector
yout = flip(transpose(reshape([ xvk_.zeta ; xvk_.eta ; xvk_.etadot ], [], nn)), 1);

% Finalize result
solver_output = odespec_finalize( ...
    sout ...
  , yout ...
  , sol ...
);

% Assign outputs
if nargout > 0
  varargout = solver_output;
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
