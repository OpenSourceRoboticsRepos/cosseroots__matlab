function varargout = reconstruction(rod, t, xk, xe, s, options)%#codegen
%% RECONSTRUCTION 
%
% Y = RECONSTRUCTION(ROD, T, XK, XES, )
%
% Y = RECONSTRUCTION(ROD, T, XK, XE, S, OPTIONS)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate reconstruction
%                           kinematics.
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
%                           solver algorithm. In case of an `ODE` solver, the
%                           options structure must be valid ODE solver options.
%                           In case of a `SPECTRAL` solver, the options
%                           structure must match the options provided by
%                           ODESPEC.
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
%   COSSEROOTS.KINEMATICS.BACKWARD COSSEROOTS.KINEMATICS.FORWARD ODESET ODE45
%   ODESPEC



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
%   2022-01-24
%       * Allow arguments `ETA0` and `QEDOT` to be omitted, assumign them equal
%       to zero if not given
%   2022-01-18
%       * Add support for spectral integration of reconstruction ODE
%   2021-12-14
%       * Rename variables of generalized strains to `QE`, `QEDOT`, `QEDDOT`
%       respectively to reduce ambiguity of variable with conventional
%       generalized coordinates Q or with a quaternion Q
%   2021-12-13
%       * Change default values of `AbsTol` and `RelTol` to 1e-6
%   2021-11-30
%       * Update to new order of arguments
%       * Update to common syntax and replace tuple `(Q0, R0)` with `G0`
%   2021-11-05
%       * Move into package `boyer2021.kinematics`
%   2021-10-07
%       * Initial release



%% Parse arguments

% RECONSTRUCTION(ROD, T, XK, XE, S)
% RECONSTRUCTION(ROD, T, XK, XE, S, OPTIONS)
narginchk(5, 6);

% RECONSTRUCTION(___)
% Y = RECONSTRUCTION(___)
nargoutchk(0, 1);

% RECONSTRUCTION(ROD, T, XK, XE, S)
if nargin < 6 || isempty(options)
  options = struct();
end



%% Algorithm

% Evaluate forward kinematics with the correct callback depending on the rod's kinematics
% solver property
fun = str2func(['cosseroots.kinematics.' , rod.KinematicsSolver , '.reconstruction']);
[varargout{1:nargout}] = fun( ...
    rod ...
  , t ...
  , xk, xe ...
  , s ...
  , options ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
