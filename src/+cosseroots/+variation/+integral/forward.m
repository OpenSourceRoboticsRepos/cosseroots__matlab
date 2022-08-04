function vy1 = forward(rod, t, xk, xe, vxk, vxe, options)%#codegen
%% FORWARD Calculate the variation of the forward projection
%
% FORWARD(ROD, T, XK, XE, VXK, VXE) calculates the variation of the backwards
% projection for a given distal state XK, elastic coordinates state XE, the
% variation of kinematic quantities quantities VXK, and of elastic coordinates
% VXE.
%
% FORWARD(ROD, T, XK, XE, VXK, VXE, OPTIONS) passes structure OPTIONS of
% additional solver options to the underlying ODExy integrator.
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
%   OPTIONS                 Options structure compatible with `ODEXY`.
%
% Outputs:
%
%   VY1                     19xV array of variation of solution at S = 1.0.
%
% See also:
%   ODE45 ODESET COSSEROOTS.VARIATION.FORWARD
%   COSSEROOTS.VARIATION.RECONSTRUCTION
%   COSSEROOTS.VARIATION.SPECTRAL.FORWARD



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-04
% Changelog:
%   2022-08-04
%       * Rename arguments XVK and XVE to VXK and VXE, respectively
%   2022-08-03
%       * Update H1 to match new definition of variation XVK and XVE
%   2022-07-26
%       * Change behavior of function: Now only returns one output which is the
%       result of the variation of the forward projection through the rod. To
%       obtain the variation at arbitrary points along the path, the user should
%       use `VARIATION.RECONSTRUCTION` with the appropriate arguments
%   2022-05-02
%       * Update function signature to accept new COSSEROOTS.STATE structures
%       make function interface cleaner
%   2022-04-22
%       * Initial release as copy from `cosseroots.kinematics.spectral.forward`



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



%% Integration

% Initialize state of integration
xk_0 = [ ...
  xk.g(:,1) ; ...
  xk.eta(:,1) ; ...
  xk.etadot(:,1) ; ...
];

% State vector of initial variations
vxk_0 = [ ...
  vxk.zeta ; ...
  vxk.eta ; ...
  vxk.etadot ; ...
];

% Initial state composed of initial state of kinematics and initial state of
% variation
x0 = [ ...
   xk_0(:) ; ...
  vxk_0(:) ; ...
];

% Span of integration
sspan = [ 0.0 , 1.0 ];

% Integrate
[~, yout] = solver( ...
    @odewrapper ...
  , sspan ...
  , x0 ...
  , odeset(options) ...
  , xe, vxe, p_ ...
);



%% Make Outputs

% Y = FORWARD(___)
vy1 = reshape(yout(end,(19 + 1):end), 18, nv);


end


function dxds = odewrapper(s, x, xe, vxe, p)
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



% Forward kinematics state structure
xk = cosseroots.state.kinematics(x(1:19));

% Forward variation state struture
vxk = cosseroots.state.variation.kinematics(reshape(x((19 + 1):end), 18, p.nv));

% Evaluate strains
[xi, xidot, xiddot] = cosseroots.kinematics.strains( ...
    p.rod ...
  , s ...
  , xe.q, xe.qdot, xe.qddot ...
);

% Build state of deformation coordinates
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

% Call ODE for forward kinematics
dxkds = cosseroots.ode.kinematics.forward(s, xk, xd, p);
% Call ODE for forward variation
dvxkds = cosseroots.ode.variation.forward(s, xk, xd, vxk, vxd, p);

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
