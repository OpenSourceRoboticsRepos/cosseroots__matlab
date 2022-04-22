function varargout = forward(rod, t, g0, qe, eta0, qedot, eta0dot, qeddot, incnu0, incqe, options)%#codegen
%% FORWARD 
%
% FORWARD(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, INCG0, INCQE)
%
% FORWARD(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, INCG0, INCQE, OPTIONS)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate forward kinematics.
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
%   ETA0DOT                 6x1 vector of proximal twist velocities.
%
%   QEDDOT                  Ex1 vector of elastic accelerations.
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
%   S                       Nx1 array of path coordinates.
%
%   Y                       Kx19 array of rod's state.
%
%   SOL                     Solution structure that can be used with DEVAL to
%                           evaluate the state at intermediate points on the
%                           integrating interval.
%
% See also:
%   COSSEROOTS.VARIATION.BACKWARD COSSEROOTS.VARIATION.RECONSTRUCTION ODESET
%   ODE45 ODESPEC



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-04-22
% Changelog:
%   2022-04-22
%       * Initial release as copy from `cosseroots.kinematics.forward`



%% Parse arguments

% FORWARD(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, INCG0, INCQE)
% FORWARD(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, INCG0, INCQE, OPTIONS)
narginchk(10, 11);

% FORWARD(___)
% SOL = FORWARD(___)
% [T, Y] = FORWARD(___)
nargoutchk(0, 2);

% FORWARD(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, INCG0, INCQE)
if nargin < 11 || isempty(options)
  options = struct();
end



%% Algorithm

% Evaluate forward kinematics with the correct callback depending on the rod's kinematics
% solver property
fun = str2func(['cosseroots.variation.' , rod.KinematicsSolver , '.forward']);
[varargout{1:nargout}] = fun( ...
    rod ...
  , t ...
  , g0, qe ...
  , eta0, qedot ...
  , eta0dot, qeddot ...
  , incnu0, incqe ...
  , options ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
