function varargout = tidm(rod, t, g0, qe, eta0, qedot, eta0dot, qeddot, F1, options)%#codegen
%% TIDM Sovle the tangent inverse dynamics model of a rod
%
% [F0QA, JACF0QA] = TIDM(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT)
%
% [F0QA, JACF0QA] = TIDM(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F1)
%
% [F0QA, JACF0QA] = TIDM(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F1, OPTIONS)
%
% F0QA_JACF0QA = TIDM(___)
%
% [F0, QA, JACF0QA] = TIDM(___)
%
% [F0, QA, JACF0, JACQA] = TIDM(___)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Time at which to evaluate TIDM.
%
%   G0                      7x1 homogeneous transformation paramter of
%                           configuration of proximal cross section.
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
%   F1                      6x1 vector of distal force in world frame.
%
% Outputs:
%
%   F0QA                    (6+E)x1 vector of proximal external forces and
%                           generalized internal stresses.
%
%   JACF0QA                 Jacobian of F0QA with respect to configuration G0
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
% Date: 2022-03-14
% Changelog:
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

% TIDM(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT)
% TIDM(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F1)
% TIDM(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F1, OPTIONS)
narginchk(8, 10);

% F0QA_JACF0QA = TIDM(___)
% [F0QA, JACF0QA] = TIDM(___)
% [F0, QA, JACF0QA] = TIDM(___)
% [F0, QA, JACF0, JACQA] = TIDM(___)
nargoutchk(0, 4);

% TIDM(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT)
if nargin < 9 || isempty(F1)
  F1 = [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ];
end

% TIDM(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F1)
if nargin < 10 || isempty(options)
  options = struct();
end



%% Algorithm

% Evaluate IDM with the correct callback depending on the rod's kinematics
% solver property
fun = str2func(['cosseroots.dynamics.' , rod.KinematicsSolver , '.tidm']);
[F0Qa, JacF0Qa] = fun( ...
    rod ...
  , t ...
  , g0, qe ...
  , eta0, qedot ...
  , eta0dot, qeddot ...
  , F1 ...
  , options ...
);

% [F0, QA, JACF0, JACQA] = TIDM(___)
if nargout > 3
  varargout = { F0Qa(1:6) , F0Qa(7:end) , JacF0Qa(1:6,:) , JacF0Qa(7:end,:) };

% [F0, QA, JACF0QA] = TIDM(___)
elseif nargout > 2
  varargout = { F0Qa(1:6) , F0Qa(7:end) , JacF0Qa };

% [F0QA, JACF0QA] = TIDM(___)
elseif nargout > 1
  varargout = { F0Qa , JacF0Qa };

% F0QA_JACF0QA = TIDM(___)
else
  varargout = { [ F0Qa , JacF0Qa ] };
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
