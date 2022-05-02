function varargout = forward(rod, t, xk, xe, xvk, xve, options)%#codegen
%% FORWARD 
%
% FORWARD(ROD, T, XK, XE, XVK, XVE)
%
% FORWARD(ROD, T, XK, XE, XVK, XVE, OPTIONS)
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
%   OPTIONS                 Options structure compatible with `ODEXY`.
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
%   ODE45 ODESET COSSEROOTS.KINEMATICS.INTEGRAL.BACKWARD
%   COSSEROOTS.KINEMATICS.INTEGRAL.RECONSTRUCTION



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-05-02
% Changelog:
%   2022-05-02
%       * Update function signature to accept new COSSEROOTS.STATE structures
%       make function interface cleaner
%   2022-04-22
%       * Initial release as copy from `cosseroots.kinematics.spectral.forward`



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

% Parameter structure
p_ = struct('rod', [], 'time', t, 'nqe', rod.NQe);
p_.rod = rod;

% Pre-allocate memory for some empty matrices
z_6_nqe   = zeros(6, nqe);



%% Integration

% Initialize state of integration
xk0 = cosseroots.state.forward( ...
    xk.g(:,1) ...
  , xk.eta(:,1) ...
  , xk.etadot(:,1) ....
);

% State vector of initial variations
xvk0 = cosseroots.state.variation.forward( ...
    [ xvk.zeta   , z_6_nqe ] ...
  , [ xvk.eta    , z_6_nqe ] ...
  , [ xvk.etadot , z_6_nqe ] ...
);

% Initial state composed of initial state of kinematics and initial state of
% variation
x0 = [ ...
  reshape([ xk0.g     ; xk.eta   ; xk.etadot ], [], 1) ; ...
  reshape([ xvk0.zeta ; xvk0.eta ; xvk0.etadot ], [], 1) ; ...
];

% Span of integration
sspan = [ 0.0 , 1.0 ];

% Integrate
[varargout{1:nargout}] = solver( ...
    @odewrapper ...
  , sspan ...
  , x0 ...
  , odeset(options) ...
  , xe, xve, p_ ...
);


end


function dxds = odewrapper(s, x, xe, xve, p)
%% ODEWRAPPER
%
% Inputs:
%
%   S                       Scalar path coordinate.
%
%   X                      (19*(7+E))x1 array of states.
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



% Number of elastic coordinates
nqe = p.nqe;

% Number of total variations
nv  = 6 + nqe;

% Split ODE state into kinematics state and kinematic variations state
xb = x(1:19);
xv = reshape(x(20:end), 18, nv);

% Forward kinematics state structure
xk = cosseroots.state.forward(xb);

% Forward variation state struture
xvk = cosseroots.state.variation.forward(xv);

% Evaluate strains
[xi, xidot, xiddot] = cosseroots.kinematics.strains( ...
    p.rod ...
  , s ...
  , xe.q, xe.qdot, xe.qddot ...
);

% Build state of deformation coordinates
xd = cosseroots.state.deformation(xi, xidot, xiddot);

% Build state of variation of deformation coordinates
% 6 x V x 1
BPhi = pagemult(p.rod.B, cosseroots.basis(p.rod, s));
vxi     = zeros(6, nv);
vxidot  = vxi;
vxiddot = vxidot;
    vxi(:,7:end,:) = pagemult(BPhi, xve.q);
 vxidot(:,7:end,:) = pagemult(BPhi, xve.qdot);
vxiddot(:,7:end,:) = pagemult(BPhi, xve.qddot);
% 18 x V x N
xvd = cosseroots.state.variation.deformation(vxi, vxidot, vxiddot);

% Call ODE for forward kinematics
dxkds = cosseroots.ode.kinematics.forward(s, xk, xd, p);
% Call ODE for forward variation
dxvkds = cosseroots.ode.variation.forward(s, xk, xvk, xd, xvd, p);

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
