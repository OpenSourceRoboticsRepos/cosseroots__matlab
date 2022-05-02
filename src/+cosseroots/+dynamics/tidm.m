function varargout = tidm(rod, t, xk, xe, xvk, xve, F1, options)%#codegen
%% TIDM Sovle the tangent inverse dynamics model of a rod
%
% [F0QA, VF0QA] = TIDM(ROD, T, XK, XE, XVK, XVE, F1)
%
% [F0QA, VF0QA] = TIDM(ROD, T, XK, XE, XVK, XVE, F1, OPTIONS)
%
% F0QA_VF0QA = TIDM(___)
%
% [F0, QA, VF0QA] = TIDM(___)
%
% [F0, QA, VF0, VQA] = TIDM(___)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Time at which to evaluate TIDM.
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
%   F1                      6x1 vector of distal force in world frame.
%
% Outputs:
%
%   F0QA                    (6+E)x1 vector of proximal external forces and
%                           generalized internal stresses.
%
%   VF0QA                   Variation of F0QA with respect to configuration G0
%                           and elastic coordinates QE.
%
%   F0                      6x1 vector of proximal external forces.
%
%   QA                      Ex1 vector of generalized internal stresses.
%
% See also:
%   COSSEROOTS.DYNAMICS.IDM



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-05-02
% Changelog:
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

% TIDM(ROD, T, XK, XE, XVK, XVE, F1)
% TIDM(ROD, T, XK, XE, XVK, XVE, F1, OPTIONS)
narginchk(7, 8);

% F0QA_JACF0QA = TIDM(___)
% [F0QA, JACF0QA] = TIDM(___)
% [F0, QA, JACF0QA] = TIDM(___)
% [F0, QA, JACF0, JACQA] = TIDM(___)
nargoutchk(0, 4);

% TIDM(ROD, T, XK, XE, XVK, XVE, F1)
if nargin < 8 || isempty(options)
  options = struct();
end



%% Algorithm

% Evaluate IDM with the correct callback depending on the rod's kinematics
% solver property
fun = str2func(['cosseroots.dynamics.' , rod.KinematicsSolver , '.tidm']);
[F0Qa, vF0Qa] = fun( ...
    rod ...
  , t ...
  , xk, xe ...
  , xvk, xve ...
  , F1 ...
  , options ...
);

% [F0, QA, JACF0, JACQA] = TIDM(___)
if nargout > 3
  varargout = { F0Qa(1:6) , F0Qa(7:end) , vF0Qa(1:6,:) , vF0Qa(7:end,:) };

% [F0, QA, JACF0QA] = TIDM(___)
elseif nargout > 2
  varargout = { F0Qa(1:6) , F0Qa(7:end) , vF0Qa };

% [F0QA, JACF0QA] = TIDM(___)
elseif nargout > 1
  varargout = { F0Qa , vF0Qa };

% F0QA_JACF0QA = TIDM(___)
else
  varargout = { [ F0Qa , vF0Qa ] };
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
