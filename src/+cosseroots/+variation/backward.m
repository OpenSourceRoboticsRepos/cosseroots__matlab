function [vF0, vQa] = backward(rod, t, k, q, F1, vk, vq, vF1, options)%#codegen
%% BACKWARD Calculate the variation of the backwards projection
%
% [VF0, VQA] = BACKWARD(ROD, T, K, Q, F1, VK, VQ, VF1) calculates the variation
% of the backwards projection for a given distal state K, elastic coordinates
% state Q, the variation of kinematic quantities quantities VK, and of elastic
% coordinates VQ, as well as distal force F1 in body frame.
%
% [VF0, VQA] = BACKWARD(ROD, T, K, Q, F1, VK, VQ, VF1, OPTIONS) passes structure
% OPTIONS of additional solver options to the underlying ODE integrator.
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate backward
%                           kinematics.
%
%   K                       Kinematic structure with fields
%                             g       7x1
%                             eta     6x1
%                             etadot  6x1
%
%   Q                       Joint state structure with fields
%                             q       Ex1
%                             qd      Ex1
%                             qddot   Ex1
%
%   F1                      Force on rod at S = 1 in local frame.
%
%   VK                      Kinematics variation structure with fields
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
%   OPTIONS                 Options structure for the underlying kinematics
%                           solver algorithm. In case of an `ODE` solver, the
%                           options structure must be valid ODE solver options.
%                           In case of a `SPECTRAL` solver, the options
%                           structure must match the options provided by
%                           ODESPEC.
%
% Outputs:
%
%   VF0                     6xV array of variation of actuation forces at
%                           proximal cross section s == 0.
%
%   VQA                     QxV array of variation of internal actuation forces
%                           at s == 0.
%
% See also:
%   ODE45 ODESPEC ODESET COSSEROOTS.VARIATION.FORWARD
%   COSSEROOTS.VARIATION.RECONSTRUCTION
%   COSSEROOTS.VARIATION.INTEGRAL.BACKWARD
%   COSSEROOTS.VARIATION.SPECTRAL.BACKWARD



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-04
% Changelog:
%   2022-08-04
%       * Add argument VF1 representing the absolute variation of the distal
%       force in distal body coordinates
%       * Move argument F1 after state structures and before variations to keep
%       alike variables together
%   2022-08-03
%       * Update H1 to match new definition of variation XVK and XVE
%   2022-07-26
%       * Change behavior of function: Now only returns one output which is the
%       result of the variation of the backward projection through the rod. To
%       obtain the variation at arbitrary points along the path, the user should
%       use `VARIATION.RECONSTRUCTION` with the appropriate arguments
%   2022-05-02
%       * Update function signature to accept new COSSEROOTS.STATE structures
%       make function interface cleaner
%   2022-04-22
%       * Initial release as copy of `cosseroots.kinematics.backward` focusing
%       only on evaluating the variation



%% Parse arguments

% BACKWARD(ROD, T, K, Q, F1, VK, VQ, VF1)
% BACKWARD(ROD, T, K, Q, F1, VK, VQ, VF1, OPTIONS)
narginchk(8, 9);

% BACKWARD(___)
% [VF0, VQA] = BACKWARD(___)
nargoutchk(2, 2);

% BACKWARD(ROD, T, K, Q, F1, VK, VQ, VF1)
if nargin < 9 || isempty(options)
  options = struct();
end



%% Algorithm

% Evaluate forward kinematics with the correct callback depending on the rod's kinematics
% solver property
fun = str2func(['cosseroots.variation.' , rod.KinematicsSolver , '.backward']);
[vF0, vQa] = fun( ...
    rod ...
  , t ...
  , k, q, F1 ...
  , vk, vq, vF1 ...
  , options ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
