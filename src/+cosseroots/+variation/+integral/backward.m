function vy0 = backward(rod, t, xk, xe, F1, vxk, vxe, vF1, options)%#codegen
%% BACKWARD Calculate the variation of the backwards projection
%
% BACKWARD(ROD, T, XK, XE, F1, VXK, VXE, VF1) calculates the variation of the
% backwards projection for a given distal state XK, elastic coordinates state
% XE, the variation of kinematic quantities quantities VXK, and of elastic
% coordinates VXE, as well as distal force F1 in body frame.
%
% BACKWARD(ROD, T, XK, XE, F1, VXK, VXE, VF1, OPTIONS) passes structure OPTIONS
% of additional solver options to the underlying ODExy integrator.
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate backwards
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
%   F1                      6x1 vector of distal force in body frame.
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
%   VF1                     6xV vector of variation of distal force in world
%                           frame.
%
%   OPTIONS                 Options structure compatible with `ODEXY`.
%
% Outputs:
%
%   VY0                     (6+E)xV array of variation of solution at
%                           S = 0.0.
%
% See also:
%   ODE45 ODESET COSSEROOTS.VARIATION.BACKWARD
%   COSSEROOTS.VARIATION.RECONSTRUCTION
%   COSSEROOTS.VARIATION.SPECTRAL.BACKWARD



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-04
% Changelog:
%   2022-08-04
%       * Add argument VF1 representing the absolute variation of the distal
%       force in distal body coordinates
%       * Move argument F1 after state structures and before variations to keep
%       alike variables together
%       * Rename arguments XVK and XVE to VXK and VXE, respectively
%   2022-08-03
%       * Fix incorrect sign of return value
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
%   2022-07-25
%       * Replace `STATE.BACKWARD` and `STATE.VARIATION.BACKWARD` with
%       `STATE.KINEMATICS` and `STATE.EFFORT` respectively with
%       `STATE.VARIATION.KINEMATICS and `STATE.VARIATION.EFFORT`
%   2022-05-02
%       * Update function signature to accept new COSSEROOTS.STATE structures
%       make function interface cleaner
%   2022-04-21
%       * Remove option `Sensitivity` since this is now in package
%       `cosseroots.sensitivity`
%   2022-03-15
%       * Update to respect new location of sensitivity ODE
%   2022-03-14
%       * Add argument `T`
%   2022-03-11
%       * Update H1 documentation: fix help for dimensions of inputs/outputs
%       * Update H1 documentation
%       * Replace all occurences of `HTP*` with `TFORM*` to stay consistent with
%       MATLAB's robotics toolbox
%   2022-03-04
%       * Replace uses of `FEVAL` with calling directly the function handle
%   2022-03-01
%       * Update H1 documentation
%   2022-02-15
%       * Fix bug in calculation of initial values of Jacobian for sensitivity
%       ODE
%       * Renaming of internal variables
%   2022-02-14
%       * Add support for providing values of Jacobian WRT X at distal end. This
%       is needed to correctly populate the TIDM
%       * Replace homogeneous transformation matrices by their parameter vector.
%       This now makes use of `htp*` instead of `tform*` functions
%       * Remove normalization of quaternions
%   2022-02-10
%       * Unify code and outsorce splitting of solution Jacobians into `SPLITJY`
%       and `SPLITJP`
%   2022-02-09
%       * Add support for Jacobian with respect to elastic coordinates
%   2022-02-03
%       * Mark all arguments required as this is the lowest-level function of
%       the kinematics model. The caller must know what they're doing.
%   2022-02-02
%       * Replace argument `VARARGIN` by `OPTIONS` structure
%   2022-02-01
%       * Introduce function `ODEWRAPPER` to unify call to ODE functions taking
%       state vector X and parameter vector P but internally requiring the rod's
%       resolved kinematic properties
%       * Update H1 documentation
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%       * Replace `BOYER2021.TFORM2CART` by `TFORM2CART`
%   2022-01-24
%       * Update syntax to match object's of class `BOYER2021.BODY.ROD`
%   2022-01-20
%       * Initial release



%% Parse arguments

% BACKWARD(ROD, T, XK, XE, F1, VXK, VXE, VF1)
% BACKWARD(ROD, T, XK, XE, F1, VXK, VXE, VF1, OPTIONS)
narginchk(8, 9);

% BACKWARD(___)
% VY0 = BACKWARD(___)
nargoutchk(0, 1);

% BACKWARD(ROD, T, XK, XE, F1, VXK, VXE, VF1)
if nargin < 9 || isempty(options)
  options = struct();
end



%% Algorithm

% Default options to ODE solver
defaultopt = struct( ...
    'AbsTol', 1e-6 ...
  , 'RelTol', 1e-6 ...
  , 'Solver', @ode45 ...
);
[options, solver, config] = cosseroots.ode.arguments(mergestructs(defaultopt, options));

% Number of elastic coordinates of rod
nqe = rod.NQe;
% Number of variations
nv  = size(vxk.zeta, 2);

% Parameter structure
p_ = struct('rod', [], 'time', t, 'nqe', rod.NQe, 'nv', nv);
p_.rod = rod;

% Pre-allocate memory for some empty matrices
z_nqe_nv = zeros(nqe, nv);



%% Integration

% Initialize state of integration
xk_0 = [ ...
  xk.g(:,1) ; ...         % 7 x 1
  xk.eta(:,1) ; ...       % 6 x 1
  xk.etadot(:,1) ; ...    % 6 x 1
  F1(:,1) ; ...           % 6 x 1
  zeros(nqe, 1) ; ...     % E x 1
];

% State vector of initial variations
vxk_0 = [ ...
  vxk.zeta ; ...                                  % 6xV
  vxk.eta ; ...                                   % 6xV
  vxk.etadot ; ...                                % 6xV
  cosseroots.variation.force(vxk.zeta, F1) ; ...  % 6xV
  z_nqe_nv ; ...                                  % ExV
];

% Initial state composed of initial state of kinematics and initial state of
% variation
x_0 = [ ...
   xk_0(:) ; ...
  vxk_0(:) ; ...
];

% Span of integration
sspan = [ 1.0 , 0.0 ];

% Integrate
[~, yout] = solver( ...
    @odewrapper ...
  , sspan ...
  , x_0 ...
  , odeset(options) ...
  , xe, vxe, p_ ....
);



%% Make Output

% Get variation at last point of integration i.e., s = 0.0 and reshape into an
% (18+6+E)xV array
vy0_ = reshape(yout(end,(19 + nv + 1):end), [], nv);

% Remove rows of the variation which correspond to [ G , ETA , ETADOT ] leaving
% us with only [ VAR_LAMBDA , VAR_QA ] / [ ZETA , QE ]
vy0 = -vy0_((18 + 1):end,:);


end


function dxds = odewrapper(s, x, xe, vxe, p)
%% ODEWRAPPER
%
% Inputs:
%
%   S                       Scalar path coordinate.
%
%   X                       (25+E+(18+V))*Vx1 array of states.
%
%   XE                      Joint state structure with fields
%                             q       Ex1
%                             qd      Ex1
%                             qddot   Ex1
%
%   VXE                     Joint state variation structure with fields
%                             q       ExV
%                             qdot    ExV
%                             qddot   ExV
%
%   P                       Parameter structure with fields
%                             rod     Rod object
%                             time    1x1
%
% Outputs:
%
%   DXDS                    (25+E)x1 array of change of states.



% Number of *
nv = p.nv;

% Split state into projection and variation
indX = 19 + nv;
 xp = x(1:indX);
vxp = reshape(x((indX + 1):end), 18 + nv, nv);

% State structures of kinematics and efforts
xk = cosseroots.state.kinematics(xp(1:19));
xf = cosseroots.state.effort(xp((19 + 1):end));

% State structure of variations of kinematics and of efforts
vxk = cosseroots.state.variation.kinematics(vxp(1:18,:));
vxf = cosseroots.state.variation.effort(vxp((18 + 1):end,:));

% Evaluate strains
[xi, xidot, xiddot] = cosseroots.kinematics.strains( ...
    p.rod ...
  , s ...
  , xe.q, xe.qdot, xe.qddot ...
);

% Build state of deformation coordinates
% 6 x N
xd = cosseroots.state.deformation(xi, xidot, xiddot);

% Evaluate variation of strains
[vxi, vxidot, vxiddot] = cosseroots.variation.strain( ...
    p.rod ...
  , s ...
  , xe, vxe ...
);

% Build state structure of deformation variation
% 6 x V x N
vxd = cosseroots.state.variation.deformation(vxi, vxidot, vxiddot);

% Call ODE for backward kinematics
dxkds = cosseroots.ode.kinematics.backward(s, xk, xd, xf, p);
% Call ODE for backward kinematics variation
dvxkds = cosseroots.ode.variation.backward(s, xk, xd, xf, vxk, vxd, vxf, p);

% Build total change of state
dxds = [ ...
  dxkds(:) ; ...
  dvxkds(:) ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
