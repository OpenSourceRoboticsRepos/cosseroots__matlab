function [F0, Qa, vF0, vQa] = tidm(rod, t, k, q, f1, vk, vq, vf1, options)%#codegen
%% TIDM Tangent inverse dynamics model for integral kinematics
%
% [F0, QA, VF0, VQA] = TIDM(ROD, T, K, Q, F1, VK, VQ, VF1)
%
% [F0, QA, VF0, VQA] = TIDM(ROD, T, K, Q, F1, VK, VQs, VF1, OPTIONS)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate TIDM.
%
%   K                       Kinematic state structure with fields
%                             g       7x1
%                             eta     6x1
%                             etadot  6x1
%
%   Q                       Joint state structure with fields
%                             q       Ex1
%                             qd      Ex1
%                             qddot   Ex1
%
%   F1                      6x1 vector of distal force in world frame.
%
%   VK                      Kinematic variation state structure with fields
%                             zeta    6xV
%                             eta     6xV
%                             etadot  6xV
%
%   VQ                      Joint state variation structure with fields
%                             q       ExV
%                             qdot    ExV
%                             qddot   ExV
%
%   VF1                     6xV vector of variation of distal force in world
%                           frame.
%
%   OPTIONS                 Options structure compatible with ODExy.
%
% Outputs:
%
%   F0                      6x1 vector of actuation forces at proximal cross
%                           section s == 0.
%
%   QA                      Qx1 vector of internal actuation forces at s == 0.
%
%   VF0                     6xV array of variation of actuation forces at
%                           proximal cross section s == 0.
%
%   VQA                     QxV array of variation of internal actuation forces
%                           at s == 0.
%
% See also:
%   COSSEROOTS.DYNAMICS.INTEGRAL.IDM COSSEROOTS.DYNAMICS.IDM
%   COSSEROOTS.KINEMATICS.FORWARD COSSEROOTS.KINEMATICS.BACKWARD ODESET



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-04
% Changelog:
%   2022-08-04
%       * Add argument VF1 representing the absolute variation of the distal
%       force in world coordinates
%       * Move argument F1 after state structures and before variations to keep
%       alike variables together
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

% TIDM(ROD, T, K, Q, F1, VK, VQ, VF1)
% TIDM(ROD, T, K, Q, F1, VK, VQ, VF1, OPTIONS)
narginchk(8, 9);

% [F0, QA, VF0, VQA] = TIDM(___)
nargoutchk(4, 4);

% TIDM(ROD, T, K, Q, F1, VK, VQ, VF1)
if nargin < 9 || isempty(options)
  options = struct();
end



%% Algorithm

% Forward integrate kinematic field from base (s = 0) to tip (s = 1) to obtain
% solution at distal end (s = 1)
 k1  = cosseroots.kinematics.integral.forward(rod, t, k, q, options);
vk1  =  cosseroots.variation.integral.forward(rod, t, k, q, vk, vq, options);

% Transform force at distal end from world frame into body frame
 g1 = state2pos(k1);
vg1 = state2pos(vk1);
 F1 = robotics.force.transform(f1, quat2tform(tform2quat(g1)));

% More readable access to variables of distal transformation and variation of
% distal transformation
vzeta1 = ang2twist(twist2ang(vg1));

% Transform global force into local frame as well as its global variation
vF1 = robotics.force.transform(vf1, quat2tform(tform2quat(g1)));

% Calculate variation of distal force F1 in body frame and add transformation of
% explicit variation into local frame
vF1_0 = -permute(adaty(F1), [2, 1, 3]) * vzeta1 + vF1;

% Backward integrate from tip (s = 1) to base (s = 0) to obtain external wrench 
% Note that s_0(1) == 1 and s_0(end) = 0
[ F0,  Qa] = cosseroots.kinematics.integral.backward(rod, t, k1, q, F1, options);
[vF0, vQa]  = cosseroots.variation.integral.backward(rod, t, k1, q, F1, vk1, vq, vF1_0, options);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
