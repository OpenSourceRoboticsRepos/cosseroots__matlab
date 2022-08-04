function vy1 = forward(rod, t, xk, xe, vxk, vxe, options)%#codegen
%% FORWARD Calculate the variation of the forward projection
%
% FORWARD(ROD, T, XK, XE, VXK, VXE) calculates the variation of the backwards
% projection for a given distal state XK, elastic coordinates state XE, the
% variation of kinematic quantities quantities VXK, and of elastic coordinates
% VXE.
%
% FORWARD(ROD, T, XK, XE, VXK, VXE, OPTIONS) passes structure OPTIONS of
% additional solver options to the underlying ODE integrator.
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate forward kinematics.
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
%   VXK                     Kinematics variation structure with fields
%                             zeta    6xV
%                             eta     6xV
%                             etadot  6xV
%
%   VXE                     Joint state variation structure with fields
%                             q       ExV
%                             qdot    ExV
%                             qddot   ExV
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
%   VY1                     19x(6+E) array of variation of solution at S = 1.0.
%
% See also:
%   ODE45 ODESPEC ODESET COSSEROOTS.VARIATION.BACKWARD
%   COSSEROOTS.VARIATION.RECONSTRUCTION
%   COSSEROOTS.VARIATION.INTEGRAL.FORWARD
%   COSSEROOTS.VARIATION.SPECTRAL.FORWARD



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-04
% Changelog:
%   2022-08-04
%       * Rename arguments XVK and XVE to VXK and VXE, respectively
%   2022-08-03
%       * Update H1 to match new definition of variation XVK and XVE
%   2022-07-26
%       * Change behavior of function: Now only returns one output which is the
%       result of the variation of the forward projection through the rod. To
%       obtain the variation at arbitrary points along the path, the user should
%       use `VARIATION.RECONSTRUCTION` with the appropriate arguments
%   2022-05-02
%       * Update function signature to accept new COSSEROOTS.STATE structures
%       make function interface cleaner
%   2022-04-22
%       * Initial release as copy of `cosseroots.kinematics.forward` focusing
%       only on evaluating the variation



%% Parse arguments

% FORWARD(ROD, T, XK, XE, VXK, VXE)
% FORWARD(ROD, T, XK, XE, VXK, VXE, OPTIONS)
narginchk(6, 7);

% FORWARD(___)
% VY1 = FORWARD(___)
nargoutchk(0, 1);

% FORWARD(ROD, T, XK, XE, VXK, VXE)
if nargin < 7 || isempty(options)
  options = struct();
end



%% Algorithm

% Evaluate forward kinematics with the correct callback depending on the rod's kinematics
% solver property
fun = str2func(['cosseroots.variation.' , rod.KinematicsSolver , '.forward']);
vy1 = fun( ...
    rod ...
  , t ...
  , xk, xe ...
  , vxk, vxe ...
  , options ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
