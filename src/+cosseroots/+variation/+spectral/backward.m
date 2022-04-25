function varargout = backward(rod, t, g1, qe, eta1, qedot, eta1dot, qeddot, varnu0, varqe, F1, options)%#codegen
%% BACKWARD 
%
% [S, Y] = BACKWARD(ROD, T, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, VARNU0, VARQE, F1)
%
% [S, Y] = BACKWARD(ROD, T, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, VARNU0, VARQE, F1, OPTIONS)
%
% SOL = BACKWARD(___)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate backwards
%                           kinematics.
%
%   G1                      7x1 homogeneous transformations of configuration of
%                           distal cross section.
%
%   QE                      Ex1 vector of elastic positions.
%
%   ETA1                    6x1 vector of distal twists.
%
%   QEDOT                   Ex1 vector of elastic velocities.
%
%   ETA1DOT                 6x1 vector of distal twist velocities.
%
%   QEDDOT                  Ex1 vector of elastic accelerations.
%
%   F1                      Force on rod at S = 1 in local frame.
%
%   OPTIONS                 Options structure compatible with `ODESPEC`.
%
% Outputs:
%
%   S                       Nx1 array of path coordinates.
%
%   Y                       Nx(25+E) array of rod's state.
%
%   SOL                     Solution structure that can be used with DEVAL to
%                           evaluate the state at intermediate points on the
%                           integrating interval.
%
% See also:
%   ODESPEC ODESET COSSEROOTS.KINEMATICS.SPECTRAL.FORWARD
%   COSSEROOTS.KINEMATICS.SPECTRAL.RECONSTRUCTION COSSEROOTS.ODE



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-04-22
% Changelog:
%   2022-04-22
%       * Initial release as adjusted copy of
%       `cosseroots.kinematics.spectral.backward`



%% Parse arguments

% BACKWARD(ROD, T, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, VARNU0, VARQE, F1)
% BACKWARD(ROD, T, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, VARNU0, VARQE, F1, OPTIONS)
narginchk(11, 12);

% BACKWARD(___)
% SOL = BACKWARD(___)
% [T, Y] = BACKWARD(___)
nargoutchk(0, 2);

% BACKWARD(ROD, T, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, VARNU0, VARQE, F1)
if nargin < 12 || isempty(options)
  options = struct();
end

% SOL = BACKWARD(___)
output_sol = nargout <= 1;



%% Algorithm

% Default options
defaultopt = struct( ...
    'Nodes', 31 ...
  , 'StepSize', 1e-3 ...
  , 'Beta', 1 / 6  ...
  , 'Gamma', 1 / 2 ...
);

% Options for spectral integration
options = mergestructs(defaultopt, options);

% Number of nodes
nn = options.Nodes;
% Number of elastic coordinates of rod
nqe = rod.NQe;
% Properties of Newmark-Beta scheme
Beta = options.Beta;
Gamma = options.Gamma;
h = options.StepSize;
BetaH = Beta * h;
% Scaling factor from position increments to velocity increments
POS2VEL = Gamma / BetaH;
% Scaling factor from position increments to acceleration increments
POS2ACC = 1 / ( BetaH * h );

% Path coordinate that goes out
sspan = [ 1.0 , 0.0 ];
sout = flip(chebpts2(nn - 1, sspan), 2);

% Quick variables of some zeros and eye matrices
e_nqe    = eye(nqe, nqe);
% e_3_3    = eye(3, 3);
% z_3_3    = zeros(3, 3);
z_3_nn   = zeros(3, nn);
z_4_nn   = zeros(4, nn);
z_6_1    = zeros(6, 1);
z_6_nn   = zeros(6, nn);
z_nqe_1  = zeros(nqe, 1);
z_nqe_nn = zeros(nqe, nn);
% Indices of elastic coordinates
idxQe = 1:nqe;

% Evaluate strains
[xi, xidot, xiddot] = cosseroots.kinematics.strains(rod, sout, qe, qedot, qeddot);



%% Kinematics backward

% Reconstruct the kinematics quantities
[~, y] = cosseroots.kinematics.spectral.backward(rod, t, g1, qe, eta1, qedot, eta1dot, qeddot, options);
y = transpose(y);
Q = y(0 + [1,2,3,4],:);
r = y(4 + [1,2,3],:);
eta    = y(7 + [1,2,3,4,5,6],:);
etadot = y(13 + [1,2,3,4,5,6],:);
lambda = y(19 + [1,2,3,4,5,6],:);
qa     = y(26:end,:);



%% Variation

% Initialize arrays of solution of variation
var_psi    = zeros(6, 6 + nqe, nn);
var_eta    = zeros(6, 6 + nqe, nn);
var_etadot = zeros(6, 6 + nqe, nn);
var_lambda = zeros(6, 6 + nqe, nn);
var_qa     = zeros(6, 6 + nqe, nn);

% Initial values for rigid coordinates
[psi1, deta1, deta1dot] = jacobian_SO3xR32SE3(g1, eta1, eta1dot, vnu, POS2VEL, POS2ACC);

% Initial values for elastic coordinates on interval [ 1.0 , 0s.0 ]
phi = cosseroots.basis(rod, sout);
vxi     = pagemult(rod.B, permute(sum(phi .* permute(e_nqe, [3, 1, 4, 2]), 2), [1, 3, 4, 2]));
vxidot  = POS2VEL * vxi;
vxiddot = POS2ACC * vxi;

% Loop over variation of each configuration variable
for ipsi = drange(1:6) % [ 1 , 2 , 3 , 4 , 5 , 6 ]
  
  % Initialize local variations
  vpsi_i    = z_6_nn;
  veta_i    = z_6_nn;
  vetadot_i = z_6_nn;
  vlambda_i = z_6_nn;
  vxi_i     = z_6_nn;
  vxidot_i  = z_6_nn;
  vxiddot_i = z_6_nn;
  vqa_i     = z_nqe_nn;
  
  % Configuration: base to tip
  [~, vpsi_i] = odespec( ...
      @(s) cosseroots.ode.variation.psi( ...
          rod ...
        , t, sout ...
        , Q, r, xi, eta, xidotb, etadot, xiddotb ...
        , vpsi_i, vxi_i, veta_i, vxidot_i, vetadot_i, vxiddot_i ...
      ) ...
    , sspan ...
    , psi1(:,ipsi) ...
    , options ...
  );
  vpsi_i = transpose(vpsi_i);
  
  % Twists: base to tip
  [~, veta_i] = odespec( ...
      @(s) cosseroots.ode.variation.eta( ...
          rod ...
        , t, sout ...
        , Q, r, xi, eta, xidot, etadot, xiddot ...
        , vpsi_i, vxi_i, veta_i, vxidot_i, vetadot_i, vxiddot_i ...
      ) ...
    , sspan ...
    , deta1(:,ipsi) ...
    , options ...
  );
  veta_i = transpose(veta_i);
  
  % Accelerations: base to tip
  [~, vetadot_i] = odespec( ...
      @(s) cosseroots.ode.variation.etadot( ...
          rod ...
        , t, sout ...
        , Q, r, xi, eta, xidot, etadot, xiddot ...
        , vpsi_i, vxi_i, veta_i, vxidot_i, vetadot_i, vxiddot_i ...
      ) ...
    , sspan ...
    , deta1dot(:,ipsi) ...
    , options ...
  );
  vetadot_i = transpose(vetadot_i);
  
  % Variation of distributed forces at ends
  vf_1 = cosseroots.forces.variation.external(rod, t, sout(1), tform(Q(:,1), r(:,1)), eta(:,1), vpsi_i(:,1), veta_i(:,1), F0, F1);
  
  % Internal stresses: tip to base
  [~, vlambda_i] = odespec( ...
      @(s) cosseroots.ode.variation.lambda( ...
          rod ...
        , t, sout ...
        , Q, r, xi, eta, xidot, etadot, xiddot, lambda ...
        , vpsi_i, vxi_i, veta_i, vxidot_i, vetadot_i, vxiddot_i, vlambda_i ...
      ) ...
    , sspan ...
    , vf_1 ...
    , options ...
  );
  vlambda_i = transpose(vlambda_i);
  
  % Generalized strain coordinates: tip to base
  [~, vqa_i] = odespec( ...
      @(s) cosseroots.ode.variation.qa( ...
          rod ...
        , t, sout ...
        , Q, r, xi, eta, xidot, etadot, xiddot, lambda, qa ...
        , vpsi_i, vxi_i, veta_i, vxidot_i, vetadot_i, vxiddot_i, vlambda_i, vqa_i ...
      ) ...
    , sspan ...
    , z_nqe_1 ...
    , options ...
  );
  vqa_i = transpose(vqa_i);
  
  % Push variations into their variables
  var_psi(:,ipsi,:)    = vpsi_i;
  var_eta(:,ipsi,:)    = veta_i;
  var_etadot(:,ipsi,:) = vetadot_i;
  var_lambda(:,ipsi,:) = vlambda_i;
  var_qa(:,ipsi,:)     = vqa_i;

end

% Variation of each elastic coordinate
for iqe = drange(idxQe)
  
  % Initialize local variations
  vpsi_i    = z_6_nn;
  veta_i    = z_6_nn;
  vetadot_i = z_6_nn;
  vlambda_i = z_6_nn;
  vxi_i     = vxi(:,:,iqe);
  vxidot_i  = vxidot(:,:,iqe);
  vxiddot_i = vxiddot(:,:,iqe);
  vqa_i     = z_nqe_nn;
  
  % Configuration: base to tip
  [~, vpsi_i] = odespec( ...
      @(s) cosseroots.ode.variation.psi( ...
          rod ...
        , t, sout ...
        , Q, r, xi, eta, xidot, etadot, xiddot ...
        , vpsi_i, vxi_i, veta_i, vxidot_i, vetadot_i, vxiddot_i ...
      ) ...
    , sspan ...
    , z_6_1 ...
    , options ...
  );
  vpsi_i = transpose(vpsi_i);
  
  % Twists: base to tip
  [~, veta_i] = odespec( ...
      @(s) cosseroots.ode.variation.eta( ...
          rod ...
        , t, sout ...
        , Q, r, xi, eta, xidot, etadot, xiddot ...
        , vpsi_i, vxi_i, veta_i, vxidot_i, vetadot_i, vxiddot_i ...
      ) ...
    , sspan ...
    , z_6_1 ...
    , options ...
  );
  veta_i = transpose(veta_i);
  
  % Accelerations: base to tip
  [~, vetadot_i] = odespec( ...
      @(s) cosseroots.ode.variation.etadot( ...
          rod ...
        , t, sout ...
        , Q, r, xi, eta, xidot, etadot, xiddot ...
        , vpsi_i, vxi_i, veta_i, vxidot_i, vetadot_i, vxiddot_i ...
      ) ...
    , sspan ...
    , z_6_1 ...
    , options ...
  );
  vetadot_i = transpose(vetadot_i);
  
  % Variation of distributed forces at end
  vf_1 = cosseroots.forces.variation.external(rod, t, sout(1), tform(Q(:,1), r(:,1)), eta(:,1), vpsi_i(:,1), veta_i(:,1), F0, F1);
  
  % Internal stresses: tip to base
  [~, vlambda_i] = odespec( ...
      @(s) cosseroots.ode.variation.lambda( ...
          rod ...
        , t, sout ...
        , Q, r, xi, eta, xidot, etadot, xiddot, lambda ...
        , vpsi_i, vxi_i, veta_i, vxidot_i, vetadot_i, vxiddot_i, vlambda_i ...
      ) ...
    , sspan ...
    , vf_1 ...
    , options ...
  );
  vlambda_i = transpose(vlambda_i);
  
  % Generalized strain coordinates: tip to base
  [~, vqa_i] = odespec( ...
      @(s) cosseroots.ode.variation.qa( ...
          rod ...
        , t, sout ...
        , Q, r, xi, eta, xidot, etadot, xiddot, lambda, qa ...
        , vpsi_i, vxi_i, veta_i, vxidot_i, vetadot_i, vxiddot_i, vlambda_i, vqa_i ...
      ) ...
    , sspan ...
    , z_nqe_1 ...
    , options ...
  );
  vqa_i = transpose(vqa_i);
  
  % Push variations into their variables
  var_psi(:,6 + iqe,:)    = vpsi_i;
  var_eta(:,6 + iqe,:)    = veta_i;
  var_etadot(:,6 + iqe,:) = vetadot_i;
  var_lambda(:,6 + iqe,:) = vlambda_i;
  var_qa(:,6 + iqe,:)     = vqa_i;
  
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
    , @cosseroots.ode.kinematics.etadot ...
    , @cosseroots.ode.kinematics.lambda ...
    , @cosseroots.ode.kinematics.qa ...
  };
  sol.extdata.options = options;
  sol.extdata.varargin = {};

end

% Build output state vector
yout = flip(transpose([ Q ; r ; eta ; etadot ; lambda ; qa ]), 1);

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
