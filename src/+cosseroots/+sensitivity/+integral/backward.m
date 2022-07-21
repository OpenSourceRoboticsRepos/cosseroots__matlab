function varargout = backward(rod, t, xk, xe, F1, options)%#codegen
%% BACKWARD 
%
% [S, Y] = BACKWARD(ROD, T, XK, XE, F1)
%
% [S, Y] = BACKWARD(ROD, T, XK, XE, F1, OPTIONS)
%
% SOL = BACKWARD(___)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate backward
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
% Date: 2022-07-21
% Changelog:
%   2022-07-21
%       * Replace all kinematic and joint arguments by their respective state
%       structures
%   2022-04-21
%       * Initial release as outsource code from `cosseroots.kinematics.backward`



%% Parse arguments

% BACKWARD(ROD, T, XK, XE, F1)
% BACKWARD(ROD, T, XK, XE, F1, OPTIONS)
narginchk(5, 6)

% BACKWARD(___)
% SOL = BACKWARD(___)
% [T, Y] = BACKWARD(___)
nargoutchk(0, 2);

% BACKWARD(ROD, T, XK, XE, F1)
if nargin < 6 || isempty(options)
  options = struct();
end



%% Algorithm

raise(MException('COSSEROOTS:NotImplemented', 'This function is currently not implemented.'));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
