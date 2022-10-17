function y1 = forward(rod, t, k, q, options)%#codegen
%% FORWARD Perform forward integration of kinematic quantities
%
% Y1 = FORWARD(ROD, T, K, Q)  integrates the forward ODE on the increasing
% interval S = [ 0.0 , 1.0 ] for proximal state K and elastic coordinates Q.
%
% Y1 = FORWARD(ROD, T, K, Q, OPTIONS) additionally passes options structure to
% the underlying ODExy integrator.
%
% To obtain any of the kinematic quantities (G, ETA, ETADOT) at arbitrary
% positions along the rod, use the function `KINEMATICS.RECONSTRUCTION` with
% appropriate inputs to reconstruct these quantities.
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to solve forward kinematics.
%
%   K                       Kinematic state structure with fields
%                             g       7x1
%                             eta     6x1
%                             etadot  6x1
%
%   Q                       Joint state structure with fields
%                             q       Ex1
%                             qd      Ex1
%                             qddot   Ex1
%
%   OPTIONS                 Options structure compatible with `ODEXY`.
%
% Outputs:
%
%   Y1                      19x1 array of rod's state at S = 1.0.
%
% See also:
%   ODE45 ODESET COSSEROOTS.KINEMATICS.INTEGRAL.BACKWARD
%   COSSEROOTS.KINEMATICS.INTEGRAL.RECONSTRUCTION
%   COSSEROOTS.KINEMATICS.RECONSTRUCTION



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-07-26
% Changelog:
%   2022-07-26
%       * Change behavior of function: Now only returns one output which is the
%       result of the forward projection through the rod. To obtain all of the
%       kinematic quantities (G, ETA, ETADOT) along the rod path, the user
%       should use `KINEMATICS.RECONSTRUCTION` from now on.
%   2022-05-02
%       * Update function signature to accept new COSSEROOTS.STATE structures
%       make function interface cleaner
%   2022-04-22
%       * Remove argument `F0`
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
%       * Mark all arguments required as this is the lowest-level function of
%       the kinematics model. The caller must know what they're doing.
%       * Fix H1 documentation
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

% FORWARD(ROD, T, K, Q)
% FORWARD(ROD, T, K, Q, OPTIONS)
narginchk(4, 5);

% FORWARD(___)
% Y = FORWARD(___)
nargoutchk(0, 1);

% FORWARD(ROD, T, K, Q)
if nargin < 5 || isempty(options)
  options = struct();
end

% Make sure state inputs are the correct format
k = double(k);
q = double(q);



%% Algorithm

% Default options to ODE solver
defaultopt = struct( ...
    'AbsTol', 1e-6 ...
  , 'RelTol', 1e-6 ...
  , 'Solver', @ode45 ...
);
[options, solver, config] = cosseroots.ode.arguments(mergestructs(defaultopt, options));

% Number of...
nq = rod.NQ;

% Parameter structure
p_ = struct( ...
    'rod'  , rod ...
  , 'time' , t ...
  , 'nq'   , nq ...
);



%% Integration

% Initial state
x0 = k(:,1);

% Span of integration
xspan = [ 0.0 , 1.0 ];

% Integrate
[~, yout] = solver( ...
    @odewrapper ...
  , xspan ...
  , x0 ...
  , odeset(options) ...
  , q, p_ ...
);



%% Make Outputs

% Y = FORWARD(___)
y1 = transpose(yout(end,:));
% Normalize quaternions
y1(1:4,:) = quatnormalized(y1(1:4,:));


end


function dkds = odewrapper(s, x, q, p)
%% ODEWRAPPER
%
% Inputs:
%
%   S                       Scalar path coordinate.
%
%   X                       Kinematic state with values
%                             [ G ; ETA ; ETADOT ]
%
%   Q                       Joint state structure with fields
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
%   DKDS                    19x1 array of change of states.



% Turn array into rigid body structure
k = x;

% Evaluate strains
[xi, xidot, xiddot] = cosseroots.kinematics.strain( ...
    p.rod ...
  , s ...
  , q ...
);

% Build state of deformation coordinates
d = cat(1, xi, xidot, xiddot);

% Call ODE
dkds = cosseroots.ode.kinematics.forward(s, k, d, p);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
