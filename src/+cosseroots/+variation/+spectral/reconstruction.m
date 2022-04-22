function varargout = reconstruction(rod, t, g0, qe, eta0, qedot, varnu0, varqe, options)%#codegen
%% RECONSTRUCTION 
%
% [S, Y] = RECONSTRUCTION(ROD, T, G0, QE, ETA0, QEDOT, VARNU0, VARQE)
%
% [S, Y] = RECONSTRUCTION(ROD, T, G0, QE, ETA0, QEDOT, VARNU0, VARQE, OPTIONS)
%
% SOL = RECONSTRUCTION(___)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate reconstruction
%                           kinematics.s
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
%   OPTIONS                 Options structure compatible with `ODESPEC`.
%
% Outputs:
%
%   S                       Nx1 array of path coordinates.
%
%   Y                       Nx13 array of rod's state.
%
%   SOL                     Solution structure that can be used with DEVAL to
%                           evaluate the state at intermediate points on the
%                           integrating interval.
%
% See also:
%   ODESPEC ODESET COSSEROOTS.KINEMATICS.SPECTRAL.BACKWARD
%   COSSEROOTS.KINEMATICS.SPECTRAL.FORWARD COSSEROOTS.ODE



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-04-22
% Changelog:
%   2022-04-22
%       * Initial release as adjusted copy of
%       `cosseroots.kinematics.spectral.reconstruction`



%% Parse arguments

% RECONSTRUCTION(ROD, T, G0, QE, ETA0, QEDOT, VARNU0, VARQE)
% RECONSTRUCTION(ROD, T, G0, QE, ETA0, QEDOT, VARNU0, VARQE, OPTIONS)
narginchk(8, 9);

% RECONSTRUCTION(___)
% SOL = RECONSTRUCTION(___)
% [T, Y] = RECONSTRUCTION(___)
nargoutchk(0, 2);

% RECONSTRUCTION(ROD, T, G0, QE, ETA0, QEDOT, VARNU0, VARQE)
if nargin < 9 || isempty(options)
  options = struct();
end

% SOL = RECONSTRUCTION(___)
output_sol = nargout <= 1;



%% Algorithm

% Options for spectral integration
options = mergestructs( ...
    struct( ...
      'Nodes', 31 ...
    ) ...
  , options ...
);

% Number of (...)
nqe = rod.NQe;
nn  = options.Nodes;

% Path coordinate that goes out
sout = flip(chebpts2(nn - 1, [ 0.0 , 1.0 ]), 2);

% Evaluate strains
[xi, xidot, xiddot] = cosseroots.kinematics.strains(rod, sout, qe, qedot, []);

% Convert transformation of rod basis into quaternion and into position
Q0 = tform2quat(g0);
R0 = tform2rotm(g0);
r0 = tform2trans(g0);

R0t = transpose(R0);



%% Kinematics reconstruction

% First, reconstruct the kinematics quantities
[~, y] = cosseroots.kinematics.spectral.reconstruction(rod, t, g0, qe, eta0, qedot, options);
y = transpose(y);
Q = y(0 + [1,2,3,4],:);
r = y(4 + [1,2,3],:);
eta    = y(7 + [1,2,3,4,5,6],:);

% Then, initialize arrays of solution of variation
var_psi = zeros(6, 6 + nqe, nn);
var_eta = zeros(6, 6 + nqe, nn);



%% Variation reconstruction

% Get variation of rotation and of position
[var_theta, var_r0] = unbundle(varnu0, 3, 3);
% Obtain "rotation matrix" from variation of rotation
theta_n = tSO3(var_theta);

% Variation of strains
phi = cosseroots.basis(rod, sout);
vxi     = pagemult(rod.B, permute(sum(phi .* permute(e_nqe, [3, 1, 4, 2]), 2), [1, 3, 4, 2]));
vxidot  = btilde * vxi;
vxiddot = atilde * vxi;

% Some memory allocation of common patrices
e_3_3 = speye(3, 3);
z_3_3 = sparse(zeros(3, 3));

% Initial values for tangents
psi0 = [ ...
  theta_n , z_3_3 ; ...
  z_3_3   , R0t  ; ...
];
deta0 = [ ...
  btilde * e_3_3    , z_3_3        ; ...
  V0_skew * theta_n , btilde * R0t ; ...
];

% Loop over variation of each configuration variable
for ipsi = drange(1:6) % [ 1 , 2 , 3 , 4 , 5 , 6 ]
  
  % Initialize variations
  vpsi_    = z_6_nn;
  vxi_     = z_6_nn;
  veta_    = z_6_nn;
  vxidot_  = z_6_nn;
  vetadot_ = z_6_nn;
  vxiddot_ = z_6_nn;
  
  % Configuration: base to tip
  [~, vpsi_] = odespec( ...
      @(s) cosseroots.ode.variation.psi( ...
          rod ...
        , t, sout ...
        , Q, r, xi, eta, xidot, etadot, xiddot ...
        , vpsi_, vxi_, veta_, vxidot_, vetadot_, vxiddot_ ...
      ) ...
    , [ 0.0 , 1.0 ] ...
    , psi0(:,ipsi) ...
    , options ...
  );
  vpsi_ = transpose(vpsi_);
  
  % Twists: base to tip
  [~, veta_] = odespec( ...
      @(s) cosseroots.ode.variation.eta( ...
          rod ...
        , t, sout ...
        , Q, r, xi, eta, xidot, etadot, xiddot ...
        , vpsi_, vxi_, veta_, vxidot_, vetadot_, vxiddot_ ...
      ) ...
    , [ 0.0 , 1.0 ] ...
    , deta0(:,ipsi) ...
    , options ...
  );
  veta_ = transpose(veta_);
  
  % Push into storage
  var_psi(:,ipsi,:) = vpsi_;
  var_eta(:,ipsi,:) = veta_;

end

% Variation of each elastic coordinate
for iqe = drange(idxQe)
  % Initialize variations
  vpsi_    = z_6_nn;
  vxi_     = vxi(:,:,iqe);
  veta_    = z_6_nn;
  vxidot_  = vxidot(:,:,iqe);
  vetadot_ = z_6_nn;
  vxiddot_ = vxiddot(:,:,iqe);
  
  % Configuration: base to tip
  [~, vpsi_] = odespec( ...
      @(s) cosseroots.ode.variation.psi( ...
          rod ...
        , t, sout ...
        , Q, r, xi, eta, xidot, etadot, xiddot ...
        , vpsi_, vxi_, veta_, vxidot_, vetadot_, vxiddot_ ...
      ) ...
    , [ 0.0 , 1.0 ] ...
    , z_6_1 ...
    , options ...
  );
  vpsi_ = transpose(vpsi_);
  
  % Twists: base to tip
  [~, veta_] = odespec( ...
      @(s) cosseroots.ode.variation.eta( ...
          rod ...
        , t, sout ...
        , Q, r, xi, eta, xidot, etadot, xiddot ...
        , vpsi_, vxi_, veta_, vxidot_, vetadot_, vxiddot_ ...
      ) ...
    , [ 0.0 , 1.0 ] ...
    , z_6_1 ...
    , options ...
  );
  veta_ = transpose(veta_);
  
  % Push into storage
  var_psi(:,6 + iqe,:) = vpsi_;
  var_eta(:,6 + iqe,:) = veta_;
  
end



%% Create output

sol = [];
if output_sol
  sol = struct();
  sol.solver = 'odespec';
  sol.extdata.odefun = { ...
      @cosseroots.ode.kinematics.q ...
    , @cosseroots.ode.kinematics.r ...
    , @cosseroots.ode.kinematics.eta ...
    , @cosseroots.ode.variation.psi ...
    , @cosseroots.ode.variation.eta ...
  };
  sol.extdata.options = options;
  sol.extdata.varargin = {};

end

% Build output state vector
yout = flip(transpose([ Q ; r ; eta ; var_psi ; var_eta ]), 1);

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
