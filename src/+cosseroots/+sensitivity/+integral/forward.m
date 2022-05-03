function varargout = forward(rod, t, g0, qe, eta0, qedot, eta0dot, qeddot, options)%#codegen
%% FORWARD 
%
% [S, Y] = FORWARD(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT)
%
% [S, Y] = FORWARD(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, OPTIONS)
%
% SOL = FORWARD(___)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate forward kinematics.
%
%   G0                      7x1 homogeneous transformations of configuration of
%                           proximal cross section.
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
%   OPTIONS                 Options structure compatible with `ODEXY`.
%
% Outputs:
%
%   S                       Nx1 array of path coordinates.
%
%   Y                       Nx19 array of rod's state.
%
%   SOL                     Solution structure that can be used with DEVAL to
%                           evaluate the state at intermediate points on the
%                           integrating interval.
%
% See also:
%   ODE45 ODESET COSSEROOTS.KINEMATICS.INTEGRAL.BACKWARD
%   COSSEROOTS.KINEMATICS.INTEGRAL.RECONSTRUCTION



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-04-21
% Changelog:
%   2022-04-21
%       * Initial release as outsource code from `cosseroots.kinematics.forward`



%% Parse arguments

% FORWARD(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT)
% FORWARD(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, OPTIONS)
narginchk(8, 9);

% FORWARD(___)
% SOL = FORWARD(___)
% [T, Y] = FORWARD(___)
nargoutchk(0, 2);

% FORWARD(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT)
if nargin < 9 || isempty(options)
  options = struct();
end



%% Algorithm

raise(MException('COSSEROOTS:NotImplemented', 'This function is currently not implemented.'));

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
