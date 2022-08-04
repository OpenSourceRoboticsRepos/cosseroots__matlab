function [F0Qa, vF0Qa] = tidm(rod, t, xk, xe, vxk, vxe, f1, options)%#codegen
%% TIDM Tangent inverse dynamics model for integral kinematics
%
% TIDM(ROD, T, XK, XE, VXK, VXE, F1)
%
% TIDM(ROD, T, XK, XE, VXK, VXE, F1, OPTIONS)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate TIDM.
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
%   VXK                     Kinematic variation state structure with fields
%                             zeta    6x6
%                             eta     6x6
%                             etadot  6x6
%
%   VXE                     Joint state variation structure with fields
%                             q       ExE
%                             qdot    ExE
%                             qddot   ExE
%
%   F1                      6x1 vector of distal force in world frame.
%
%   OPTIONS                 Options structure compatible with ODESET.
%
% Outputs:
%
%   F0                      6x1 vector of proximal external forces.
%
%   QA                      Ex1 vector of generalized internal stresses.
%
% See also:
%   COSSEROOTS.DYNAMICS.INTEGRAL.IDM COSSEROOTS.DYNAMICS.IDM
%   COSSEROOTS.KINEMATICS.FORWARD COSSEROOTS.KINEMATICS.BACKWARD ODESET



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-04
% Changelog:
%   2022-08-04
%       * Rename arguments XVK and XVE to VXK and VXE, respectively
%   2022-07-25
%       * Change argument `F1` to be expected given in world frame
%   2022-03-14
%       * Add argument `T`
%   2022-03-11
%       * Update H1 documentation: fix help for dimensions of inputs/outputs
%       * Update H1 documentation
%       * Replace all occurences of `HTP*` with `TFORM*` to stay consistent with
%       MATLAB's robotics toolbox
%   2022-03-01
%       * Update H1 documentation
%   2022-02-16
%       * Fix H1 documentation since all arguments are required
%   2022-02-14
%       * Add support to pass values of Jacobian after forward kinematics solver
%       along to backwards kinematics
%       * Replace homogeneous transformation matrices by their parameter vector.
%       This now makes use of `htp*` instead of `tform*` functions
%   2022-02-13
%       * Replace funciton `MERGESTRUCT` with `MERGESTRUCTS`
%   2022-02-11
%       * Initial release



%% Parse arguments

% TIDM(ROD, T, XK, XE, VXK, VXE, F1)
% TIDM(ROD, T, XK, XE, VXK, VXE, F1, OPTIONS)
narginchk(7, 8);

% [F0QA, VF0QA] = TIDM(___)
nargoutchk(2, 2);

% TIDM(ROD, T, XK, XE, VXK, VXE, F1)
if nargin < 8 || isempty(options)
  options = struct();
end



%% Algorithm

raise(MException('COSSEROOTS:NotImplemented', 'This function is currently not implemented.'));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
