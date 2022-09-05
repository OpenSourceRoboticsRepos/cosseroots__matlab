function vy = reconstruction(rod, t, k, q, vk, vq, s, options)%#codegen
%% RECONSTRUCTION 
%
% VY = RECONSTRUCTION(ROD, T, K, Q, VK, VQ, S)
%
% VY = RECONSTRUCTION(ROD, T, K, Q, VK, VQ, S, OPTIONS)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate reconstruction
%                           kinematics.
%
%   K                       Kinematic structure with fields
%                             g       7x1
%                             eta     6x1
%                             etadot  6x1
%
%   Q                       Joint state structure with fields
%                             q       Ex1
%                             qd      Ex1
%                             qddot   Ex1
%
%   VK                      Kinematics variation structure with fields
%                             zeta    6xV
%                             eta     6xV
%                             etadot  6xV
%
%   VQ                      Joint state variation structure with fields
%                             q       ExV
%                             qdot    ExV
%                             qddot   ExV
% 
%   S                       1xN array of path coordinates at which to
%                           reconstruct the kinematic variations.
%
%   OPTIONS                 Options structure compatible with `ODEXY`.
%
% Outputs:
%
%   VY                      18xVxN array of variation of each kinematics
%                           equation for all V variation variables at N
%                           samples along the path.
%
% See also:
%   ODE45 ODESET COSSEROOTS.KINEMATICS.INTEGRAL.BACKWARD
%   COSSEROOTS.KINEMATICS.INTEGRAL.FORWARD



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-04
% Changelog:
%   2022-08-04
%       * Rename arguments XVK and XVE to VXK and VXE, respectively
%   2022-08-03
%       * Update H1 to match new definition of variation XVK and XVE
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

% RECONSTRUCTION(ROD, T, K, Q, VK, VQ, S)
% RECONSTRUCTION(ROD, T, K, Q, VK, VQ, S, OPTIONS)
narginchk(7, 8);

% RECONSTRUCTION(___)
% VY = RECONSTRUCTION(___)
nargoutchk(0, 1);

% RECONSTRUCTION(ROD, T, K, Q, VK, VQ, S)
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
nv  = size(vk.zeta, 2);

% Parameter structure
p_ = struct('rod', [], 'time', t, 'nqe', rod.NQe, 'nv', nv);
p_.rod = rod;



%% Integration

% Initialize state of integration
xk_0 = [ ...
  k.g(:,1) ; ...
  k.eta(:,1) ; ...
  k.etadot(:,1) ; ...
];

% State vector of initial variations
vxk_0 = [ ...
  vk.zeta ; ...
  vk.eta ; ...
  vk.etadot ; ...
];

% Initial state composed of initial state of kinematics and initial state of
% variation
x0 = [ ...
   xk_0(:) ; ...
  vxk_0(:) ; ...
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
  , q, vq, p_ ...
);



%% Make Outputs

% Evaluate states along path
vy = reshape(deval(sol, s, (19 + 1):size(sol.y,1)), 18, nv, numel(s));


end


function dxds = odewrapper(s, x, q, vq, p)
%% ODEWRAPPER
%
% Inputs:
%
%   S                       Scalar path coordinate.
%
%   X                       (13+12*V)x1 array of states.
%
%   Q                       Joint state structure with fields
%                             q       Ex1
%                             qd      Ex1
%                             qddot   Ex1
%
%   VQ                      Joint state variation structure with fields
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



% Reconstruction kinematics state structure
k = cosseroots.state.kinematics(x(1:19));

% Reconstruction variation state struture
vk = cosseroots.state.variation.kinematics(reshape(x((19 + 1):end), 18, p.nv));

% Evaluate strains
[xi, xidot, xiddot] = cosseroots.kinematics.strains( ...
    p.rod ...
  , s ...
  , q.q, q.qdot, q.qddot ...
);

% Build state of deformation coordinates
d = cosseroots.state.deformation(xi, xidot, xiddot);

% Evaluate variation of strains
[vxi, vxidot, vxiddot] = cosseroots.variation.strain( ...
    p.rod ...
  , s ...
  , q, vq ...
);

% Build state structure of deformation variation
% 6 x V x N
vd = cosseroots.state.variation.deformation(vxi, vxidot, vxiddot);

% Call ODE for reconstruction kinematics
dkds = cosseroots.ode.kinematics.forward(s, k, d, p);
% Call ODE for reconstruction  variation
dvkds = cosseroots.ode.variation.forward(s, k, d, vk, vd, p);

% Build total change of state
dxds = [ ...
  dkds(:) ; ...
  dvkds(:) ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
