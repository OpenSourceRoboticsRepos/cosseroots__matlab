function varargout = backward(rod, t, xk, xe, xvk, xve, F1, options)%#codegen
%% BACKWARD 
%
% [S, Y] = BACKWARD(ROD, T, XK, XE, XVK, XVE, F1)
%
% [S, Y] = BACKWARD(ROD, T, XK, XE, XVK, XVE, F1, OPTIONS)
%
% SOL = BACKWARD(___)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate backward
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
%                             zeta    6x1
%                             eta     6x1
%                             etadot  6x1
%
%   XVE                     Joint state variation structure with fields
%                             q       Ex1
%                             qdot    Ex1
%                             qddot   Ex1
%
%   F1                      Force on rod at S = 1 in local frame.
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
%   Y                       Nx(25+E) array of rod's state.
%
%   SOL                     Solution structure that can be used with DEVAL to
%                           evaluate the state at intermediate points on the
%                           integrating interval.
%
% See also:
%   COSSEROOTS.VARIATION.FORWARD COSSEROOTS.VARIATION.RECONSTRUCTION ODESET
%   ODE45 ODESPEC



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-05-02
% Changelog:
%   2022-05-02
%       * Update function signature to accept new COSSEROOTS.STATE structures
%       make function interface cleaner
%   2022-04-22
%       * Initial release as copy of `cosseroots.kinematics.backward` focusing
%       only on evaluating the variation



%% Parse arguments

% BACKWARD(ROD, T, XK, XE, XVK, XVE, F1)
% BACKWARD(ROD, T, XK, XE, XVK, XVE, F1, OPTIONS)
narginchk(7, 8);

% BACKWARD(___)
% SOL = BACKWARD(___)
% [T, Y] = BACKWARD(___)
nargoutchk(0, 2);

% BACKWARD(ROD, T, XK, XE, XVK, XVE, F1)
if nargin < 8 || isempty(options)
  options = struct();
end



%% Algorithm

% Evaluate forward kinematics with the correct callback depending on the rod's kinematics
% solver property
fun = str2func(['cosseroots.variation.' , rod.KinematicsSolver , '.backward']);
[varargout{1:nargout}] = fun( ...
    rod ...
  , t ...
  , xk, xe ...
  , xvk, xve ...
  , F1 ...
  , options ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
