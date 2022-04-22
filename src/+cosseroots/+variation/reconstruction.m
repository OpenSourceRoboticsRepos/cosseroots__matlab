function varargout = reconstruction(rod, t, g0, qe, eta0, qedot, incnu0, incqe, options)%#codegen
%% RECONSTRUCTION 
%
% RECONSTRUCTION(ROD, T, G0, QE, ETA0, QEDOT, INCG0, INCQE)
%
% RECONSTRUCTION(ROD, T, G0, QE, ETA0, QEDOT, INCG0, INCQE, OPTIONS)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate reconstruction
%                           kinematics.
%
%   G0                      7x1 homogeneous transformation paramter of
%                           configuration of proximal cross section.
%
%   QE                      Ex1 vector of elastic positions.
%
%   ETA0                    6x1 vector of proximal twists.
%
%   QEDOT                   Ex1 vector of elastic velocities.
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
%   COSSEROOTS.VARIATION.BACKWARD COSSEROOTS.VARIATION.FORWARD ODESET ODE45
%   ODESPEC



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-04-22
% Changelog:
%   2022-04-22
%       * Initial release as adjusted copy of
%       `cosseroots.kinematics.reconstruction`



%% Parse arguments

% RECONSTRUCTION(ROD, T, G0, QE, ETA0, QEDOT, INCG0, INCQE)
% RECONSTRUCTION(ROD, T, G0, QE, ETA0, QEDOT, INCG0, INCQE, OPTIONS)
narginchk(8, 9);

% RECONSTRUCTION(___)
% SOL = RECONSTRUCTION(___)
% [T, Y] = RECONSTRUCTION(___)
nargoutchk(0, 2);

% RECONSTRUCTION(ROD, T, G0, QE, ETA0, QEDOT, INCG0, INCQE)
if nargin < 9 || isempty(options)
  options = struct();
end



%% Algorithm

% Evaluate forward kinematics with the correct callback depending on the rod's kinematics
% solver property
fun = str2func(['cosseroots.variation.' , rod.KinematicsSolver , '.reconstruction']);
[varargout{1:nargout}] = fun( ...
    rod ...
  , t ...
  , g0, qe ...
  , eta0, qedot ...
  , incnu0, incqe ...
  , options ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
