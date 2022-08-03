function varargout = reconstruction(rod, t, xk, xe, xvk, xve, options)%#codegen
%% RECONSTRUCTION 
%
% [S, Y] = RECONSTRUCTION(ROD, T, XK, XE, XVK, XVE)
%
% [S, Y] = RECONSTRUCTION(ROD, T, XK, XE, XVK, XVE, OPTIONS)
%
% SOL = RECONSTRUCTION(___)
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
%                             zeta    6xV
%                             eta     6xV
%                             etadot  6xV
%
%   XVE                     Joint state variation structure with fields
%                             q       ExV
%                             qdot    ExV
%                             qddot   ExV
% 
%   S                       1xN array of path coordinates at which to
%                           reconstruct the kinematic variations.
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
%   VY                      18xVxN array of variation of each kinematics
%                           equation for all V variation variables at N samples
%                           along the path.
%
% See also:
%   COSSEROOTS.VARIATION.BACKWARD COSSEROOTS.VARIATION.FORWARD ODESET ODE45
%   ODESPEC



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-03
% Changelog:
%   2022-08-03
%       * Update H1 to match new definition of variation XVK and XVE
%   2022-07-27
%       * Change behavior of function to reconstruct all kinematic quantities
%       along the path coordinate.
%   2022-05-02
%       * Update function signature to accept new COSSEROOTS.STATE structures
%       make function interface cleaner
%   2022-04-22
%       * Initial release as copy of `cosseroots.kinematics.reconstruction`
%       focusing only on evaluating the variation



%% Parse arguments

% RECONSTRUCTION(ROD, T, XK, XE, XVK, XVE)
% RECONSTRUCTION(ROD, T, XK, XE, XVK, XVE, OPTIONS)
narginchk(6, 7);

% RECONSTRUCTION(___)
% SOL = RECONSTRUCTION(___)
% [T, Y] = RECONSTRUCTION(___)
nargoutchk(0, 2);

% RECONSTRUCTION(ROD, T, XK, XE, XVK, XVE)
if nargin < 7 || isempty(options)
  options = struct();
end



%% Algorithm

% Evaluate forward kinematics with the correct callback depending on the rod's kinematics
% solver property
fun = str2func(['cosseroots.variation.' , rod.KinematicsSolver , '.reconstruction']);
[varargout{1:nargout}] = fun( ...
    rod ...
  , t ...
  , xk, xe ...
  , xvk, xve ...
  , options ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
