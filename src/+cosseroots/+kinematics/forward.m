function y1 = forward(rod, t, xk, xe, options)%#codegen
%% FORWARD Perform forward integration of kinematic quantities
%
% Y1 = FORWARD(ROD, T, XK, XE)  integrates the forward ODE on the increasing
% interval S = [ 0.0 , 1.0 ] for proximal state XK and elastic coordinates XE.
%
% Y1 = FORWARD(ROD, T, XK, XE, OPTIONS) additionally passes options
% structure to the underlying integrator. Depending on the rod body's
% configuration, this is either ODESPEC or ODE45.
%
% To obtain any of the kinematic quantities (G, ETA, ETADOT) at arbitrary
% positions along the rod, use the function `KINEMATICS.RECONSTRUCTION` with
% appropriate inputs to reconstruct these quantities.
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate forward kinematics.
%
%   XK                      Kinematic state structure with fields
%                             g       7x1
%                             eta     6x1
%                             etadot  6x1
%
%   XE                      Joint state structure with fields
%                             q       Ex1
%                             qd      Ex1
%                             qddot   Ex1
%
%   OPTIONS                 Options structure for the underlying kinematics
%                           solver algorithm. In case of an `INTEGRAL` solver,
%                           the options structure must be valid ODE solver
%                           options. In case of a `SPECTRAL` solver, the options
%                           structure must match the options provided by
%                           ODESPEC.
%
% Outputs:
%
%   Y1                      19x1 array of rod's state at S = 1.
%
% See also:
%   COSSEROOTS.KINEMATICS.BACKWARD COSSEROOTS.KINEMATICS.RECONSTRUCTION ODESET
%   ODE45 ODESPEC COSSEROOTS.KINEMATICS.RECONSTRUCTION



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
%       * Remove argument `F0` to simplify interface
%       * Fix incorrect nargoutchk. Function supports only up to 2 outputs, not
%       3
%   2022-03-14
%       * Add argument `T`
%   2022-03-11
%       * Update H1 documentation: fix help for dimensions of inputs/outputs
%   2022-03-02
%       * Replace `FEVAL` by calling directly the function handle
%   2022-03-01
%       * Update H1 documentation
%   2022-02-02
%       * Replace argument `VARARGIN` by `OPTIONS` structure
%       * Remove argument `SOLVER` and replace by checking `KINEMATICSSOLVER`
%       property of `ROD` object.
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%   2022-01-18
%       * Add support for spectral integration of reconstruction ODE
%   2022-01-18
%       * Rename argument `F1` to `F0` to correctly match model variable name
%   2021-12-14
%       * Rename variables of generalized strains to `QE`, `QEDOT`, `QEDDOT`
%       respectively to reduce ambiguity of variable with conventional
%       generalized coordinates Q or with a quaternion Q
%   2021-12-13
%       * Change default values of `AbsTol` and `RelTol` to 1e-6
%   2021-11-30
%       * Update to new order of arguments
%       * Update to common syntax and replace tuple `(Q0, R0)` with `G0`
%   2021-11-12
%       * Add "fake" argument `F1` to have interface be same with
%       `BOYER2021.KINEMATICS.BACKWARD`
%   2021-11-05
%       * Move into package `boyer2021.kinematics`
%   2021-10-07
%       * Initial release



%% Parse arguments

% FORWARD(ROD, T, XK, XE)
% FORWARD(ROD, T, XK, XE, OPTIONS)
narginchk(4, 5);

% FORWARD(___)
% Y = FORWARD(___)
nargoutchk(0, 1);

% FORWARD(ROD, T, XK, XE)
if nargin < 5 || isempty(options)
  options = struct();
end



%% Algorithm

% Evaluate forward kinematics with the correct callback depending on the rod's kinematics
% solver property
fun = str2func(['cosseroots.kinematics.' , rod.KinematicsSolver , '.forward']);
y1 = fun( ...
    rod ...
  , t ...
  , xk ...
  , xe ...
  , options ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
