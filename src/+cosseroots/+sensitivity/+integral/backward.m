function varargout = backward(rod, t, g1, qe, eta1, qedot, eta1dot, qeddot, F1, options)%#codegen
%% BACKWARD 
%
% [S, Y] = BACKWARD(ROD, T, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, F1)
%
% [S, Y] = BACKWARD(ROD, T, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, F1, OPTIONS)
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
%   G1                      7x1 homogeneous transformations of configuration of
%                           distal cross section.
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
%   OPTIONS                 Options structure compatible with `ODEXY`.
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
%   ODE45 ODESET COSSEROOTS.KINEMATICS.INTEGRAL.FORWARD
%   COSSEROOTS.KINEMATICS.INTEGRAL.RECONSTRUCTION



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-04-21
% Changelog:
%   2022-04-21
%       * Initial release as outsource code from `cosseroots.kinematics.backward`



%% Parse arguments

% BACKWARD(ROD, T, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, F1)
% BACKWARD(ROD, T, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, F1, OPTIONS)
narginchk(9, 10);

% BACKWARD(___)
% SOL = BACKWARD(___)
% [T, Y] = BACKWARD(___)
nargoutchk(0, 2);

% BACKWARD(ROD, T G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, F1)
if nargin < 10 || isempty(options)
  options = struct();
end



%% Algorithm

raise(MException('COSSEROOTS:NotImplemented', 'This function is currently not implemented.'));

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
