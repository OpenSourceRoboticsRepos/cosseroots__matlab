function [F0, Qa, vF0, vQA] = tidm(rod, t, k, q, f1, vk, vq, vf1, options)%#codegen
%% TIDM Sovle the tangent inverse dynamics model of a rod
%
% [F0, QA, VF0, VQA] = TIDM(ROD, T, K, Q, F1, VK, VQ, VF1)
%
% [F0, QA, VF0, VQA] = TIDM(ROD, T, K, Q, F1, VK, VQ, VF1, OPTIONS)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Time at which to evaluate TIDM.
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
%   OPTIONS                 Options structure for the underlying kinematics
%                           solver algorithm. In case of an `ODE` solver, the
%                           options structure must be valid ODE solver options.
%                           In case of a `SPECTRAL` solver, the options
%                           structure must match the options provided by
%                           ODESPEC.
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
%
% See also:
%   COSSEROOTS.DYNAMICS.IDM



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
%   2022-05-02
%       * Update function signature to accept new COSSEROOTS.STATE structures
%       make function interface cleaner
%   2022-03-14
%       * Add argument `T`
%   2022-03-11
%       * Update H1 documentation: fix help for dimensions of inputs/outputs
%   2022-03-02
%       * Replace `FEVAL` by calling directly the function handle
%   2022-03-01
%       * Update H1 documentation
%   2022-02-11
%       * Add output sequence `[F0, QA, JACF0, JACQA]`
%       * Add argument `OPTIONS`
%   2022-02-08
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

% Evaluate IDM with the correct callback depending on the rod's kinematics
% solver property
fun = str2func(['cosseroots.dynamics.' , rod.KinematicsSolver , '.tidm']);
[F0, Qa, vF0, vQA] = fun( ...
    rod ...
  , t ...
  , k, q, f1 ...
  , vk, vq, vf1 ...
  , options ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
