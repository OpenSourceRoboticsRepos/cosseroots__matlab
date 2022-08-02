function varargout = reconstruction(rod, t, xk, xe, options)%#codegen
%% RECONSTRUCTION Calculate sensitivities of the reconstruction ODE
%
% RECONSTRUCTION(ROD, T, XK, XE)
%
% RECONSTRUCTION(ROD, T, XK, XE, OPTIONS)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate reconstruction
%                           sensitivities.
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
% Date: 2022-07-21
% Changelog:
%   2022-07-21
%       * Replace all kinematic and joint arguments by their respective state
%       structures
%   2022-04-21
%       * Initial release as copy of `cosseroots.kinematics.reconstruction`
%       focusing only on evaluating the sensitivities



%% Parse arguments

% RECONSTRUCTION(ROD, T, XK, XE)
% RECONSTRUCTION(ROD, T, XK, XE, OPTIONS)
narginchk(4, 5);

% RECONSTRUCTION(___)
% SOL = RECONSTRUCTION(___)
% [T, Y] = RECONSTRUCTION(___)
nargoutchk(0, 2);

% RECONSTRUCTION(ROD, T, XK, XE)
if nargin < 5 || isempty(options)
  options = struct();
end



%% Algorithm

% Evaluate forward kinematics with the correct callback depending on the rod's kinematics
% solver property
fun = str2func(['cosseroots.sensitivity.' , rod.KinematicsSolver , '.reconstruction']);
[varargout{1:nargout}] = fun( ...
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
