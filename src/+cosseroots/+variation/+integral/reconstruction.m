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
%   OPTIONS                 Options structure compatible with `ODEXY`.
%
% Outputs:
%
%   VY                      18x(6+E)xN array of variation of each kinematics
%                           equation for all (6+E) variation variables at N
%                           samples along the path.
%
% See also:
%   ODE45 ODESET COSSEROOTS.KINEMATICS.INTEGRAL.BACKWARD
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
%       * Renaming of internal variables
%   2022-02-14
%       * Replace homogeneous transformation matrices by their parameter vector.
%       This now makes use of `htp*` instead of `tform*` functions
%       * Remove normalization of quaternions
%   2022-02-10
%       * Unify code and outsorce splitting of solution Jacobians into `SPLITJY`
%       and `SPLITJP`
%   2022-02-09
%       * Add support for Jacobian with respect to elastic coordinates
%   2022-02-03
%       * Fix H1 documentation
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

% RECONSTRUCTION(ROD, T, XK, XE, XVK, XVE, S)
% RECONSTRUCTION(ROD, T, XK, XE, XVK, XVE, S, OPTIONS)
narginchk(7, 8);

% RECONSTRUCTION(___)
% VY = RECONSTRUCTION(___)
nargoutchk(0, 1);

% RECONSTRUCTION(ROD, T, G0, QE, ETA0, QEDOT, S)
if nargin < 8 || isempty(options)
  options = struct();
end

% Ensure path coordinate is at least two values
if length(s) < 2
  error('COSSEROOTS:RECONSTRUCTION:InvalidSizeS', 'Invalid size for path vector `S`. Must be at least two elements but was %d.', numel(s));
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
nv  = 6 + nqe;

% Parameter structure
p_ = struct('rod', [], 'time', t, 'nqe', rod.NQe, 'nv', nv);
p_.rod = rod;

% Pre-allocate memory for some empty matrices
z_6_nqe   = zeros(6, nqe);



%% Integration

% Initialize state of integration
xk0 = [ ...
  xk.g(:,1) ; ...
  xk.eta(:,1) ; ...
  xk.etadot(:,1) ; ...
];

% Ensure the number of columns of the kinematic variations matches 6+E
if size(xvk.zeta, 2) == 6
  xvk.zeta   = [ xvk.zeta   , z_6_nqe ];
  xvk.eta    = [ xvk.eta    , z_6_nqe ];
  xvk.etadot = [ xvk.etadot , z_6_nqe ];
end

% State vector of initial variations
xvk0 = [ ...
  xvk.zeta ; ...
  xvk.eta ; ...
  xvk.etadot ; ...
];

% Initial state composed of initial state of kinematics and initial state of
% variation
x0 = [ ...
  xk0(:) ; ...
  xvk0(:) ; ...
];

% Span of integration
% In case of a decreasing path vector, we will integrate on the backward
% abscissae
if sign(s(end) - s(1)) < 0
  sspan = [ 1.0 , 0.0 ];

% In case of an increasing path vector, we will integrate on the forward
% abscissae
else
  sspan = [ 0.0 , 1.0 ];
  
end

% Integrate
sol = solver( ...
    @odewrapper ...
  , sspan ...
  , x0 ...
  , odeset(options) ...
  , xe, xve, p_ ...
);



%% Make Outputs

% Evaluate states along path
vy = reshape(deval(sol, s, (19 + 1):size(sol.y,1)), 18, 6 + nqe, numel(s));


end


function dxds = odewrapper(s, x, xd, xvd, p)
%% ODEWRAPPER
%
% Inputs:
%
%   S                       Scalar path coordinate.
%
%   X                       (13+12*(6+E))x1 array of states.
%
%   XE                      Joint state structure with fields
%                             q       Ex1
%                             qd      Ex1
%                             qddot   Ex1
%
%   P                       Parameter structure with fields
%                             rod     Rod object
%                             time    1x1
%
% Outputs:
%
%   DXDS                    (25+E)x1 array of change of states.



% Number of total variations
nv  = p.nv;

% Split ODE state into kinematics state and kinematic variations state
xr = x(1:19);
xv = reshape(x((19 + 1):end), 18, nv);

% Reconstruction kinematics state structure
xk = cosseroots.state.kinematics(xr);

% Reconstruction variation state struture
xvk = cosseroots.state.variation.kinematics(xv);

% Evaluate strains
[xi, xidot, xiddot] = cosseroots.kinematics.strains( ...
    p.rod ...
  , s ...
  , xd.q, xd.qdot, xd.qddot ...
);

% Build state of deformation coordinates
xd = cosseroots.state.deformation(xi, xidot, xiddot);

% Build state of variation of deformation coordinates
% 6 x V x 1
BPhi    = pagemult(p.rod.B, cosseroots.basis(p.rod, s));
vxi     = zeros(6, nv);
vxidot  = vxi;
vxiddot = vxi;
    vxi(:,7:end,:) = pagemult(BPhi, xvd.q);
 vxidot(:,7:end,:) = pagemult(BPhi, xvd.qdot);
vxiddot(:,7:end,:) = pagemult(BPhi, xvd.qddot);
% 12 x V x N
xvd = cosseroots.state.variation.deformation(vxi, vxidot, vxiddot);

% Call ODE for reconstruction kinematics
dxkds = cosseroots.ode.kinematics.forward(s, xk, xd, p);
% Call ODE for reconstruction  variation
dxvkds = cosseroots.ode.variation.forward(s, xk, xd, xvk, xvd, p);

% Build total change of state
dxds = [ ...
  dxkds(:) ; ...
  dxvkds(:) ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
