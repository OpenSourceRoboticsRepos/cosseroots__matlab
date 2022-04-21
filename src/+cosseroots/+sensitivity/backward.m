function varargout = backward(rod, t, g1, qe, eta1, qedot, eta1dot, qeddot, F1, options)%#codegen
%% BACKWARD Calculate sensitivities of the backward ODE
%
% BACKWARD(ROD, T, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT)
%
% BACKWARD(ROD, T, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, F1)
%
% BACKWARD(ROD, T, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, F1, OPTIONS)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate backward
%                           kinematics.
%
%   G1                      7x1 homogeneous transformation paramter of
%                           configuration of distal cross section.
%
%   QE                      Ex1 vector of elastic positions.
%
%   ETA1                    6x1 vector of distal twists.
%
%   QEDOT                   Ex1 vector of elastic velocities.
%
%   ETA1DOT                 6x1 vector of distal twist velocities.
%
%   QEDDOT                  Ex1 vector of elastic accelerations.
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
%   COSSEROOTS.KINEMATICS.FORWARD COSSEROOTS.KINEMATICS.RECONSTRUCTION ODESET
%   ODE45 ODESPEC



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-04-21
% Changelog:
%   2022-04-21
%       * Initial release as copy of `cosseroots.kinematics.backward` focusing
%       only on evaluating the sensitivities



%% Parse arguments

% BACKWARD(ROD, T, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT)
% BACKWARD(ROD, T, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, F1)
% BACKWARD(ROD, T, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, F1, OPTIONS)
narginchk(8, 10);

% BACKWARD(___)
% SOL = BACKWARD(___)
% [T, Y] = BACKWARD(___)
nargoutchk(0, 2);

% BACKWARD(ROD, T, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT)
% BACKWARD(ROD, T, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, [], OPTIONS)
if nargin < 8 || isempty(F1)
  F1 = [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ];
end

% BACKWARD(ROD, T, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, F1)
if nargin < 10 || isempty(options)
  options = struct();
end



%% Algorithm

% Evaluate forward kinematics with the correct callback depending on the rod's kinematics
% solver property
fun = str2func(['cosseroots.sensitivity.' , rod.KinematicsSolver , '.backward']);
[varargout{1:nargout}] = fun( ...
    rod ...
  , t ...
  , g1, qe ...
  , eta1, qedot ...
  , eta1dot, qeddot ...
  , F1 ...
  , options ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
