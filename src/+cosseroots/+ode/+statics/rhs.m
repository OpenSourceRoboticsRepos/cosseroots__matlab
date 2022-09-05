function dqds = rhs(rod, t, k, q, F1, options)%#codegen
%% RHS
%
% DQDS = RHS(ROD, T, K, Q, F1)
%
% DQDS = RHS(ROD, T, K, Q, F1, OPTIONS)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate right-hand side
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
%   F1                      6x1 vector of distal rod forces in body frame.
%
% Outputs:
%
%   DQDS                    Ex1 array of change of state of first-order
%                           quasi-statics ODE.
%
% See also:
%   COSSEROOTS.ODE.STATICS.MASS COSSEROOTS.STATICS.ODE COSSEROOTS.DYNAMICS.IDM



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-28
% Changelog:
%   2022-08-28
%       * Update function to respect new return value of IDM (including Hee * q)
%   2022-05-02
%       * Update function signature to accept new COSSEROOTS.STATE structures
%       make function interface cleaner
%   2022-03-11
%       * Change arguments to `Q, R, QE, F1` to be in line with other ODE
%       functions
%   2022-03-01
%       * Update H1 documentation
%   2022-02-14
%       * Replace homogeneous transformation matrices by their parameter vector.
%       This now makes use of `htp*` instead of `tform*` functions
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%   2022-01-24
%       * Update syntax to match object's of class `BOYER2021.BODY.ROD`
%   2022-01-21
%       * Update H1 documentation
%       * Remove argument `VARARGIN`
%       * Move into package `BOYER2021.ODE.STATICS`
%       * Rename to `RHS`
%   2021-12-17
%       * Add `G0` as function argument
%       * Replace use of `ROD.G0` with argument `G0`
%       * Replace use of `ROD.ETA0DOT` with 0 (zero)
%       * Fix H1 documentation
%   2021-12-14
%       * Respect new location of IDM algorithm
%       * Add section "See also" in H1
%       * Rename variables of generalized strains to `QE`, `QEDOT`, `QEDDOT`
%       respectively to reduce ambiguity of variable with conventional
%       generalized coordinates Q or with a quaternion Q
%   2021-11-30
%       * Update to new order of arguments
%   2021-10-20
%       * Initial release



%% Parse arguments

% RHS(ROD, T, K, Q, F1)
% RHS(ROD, T, K, Q, F1, OPTIONS)
narginchk(5, 6);

% RHS(___)
% DQDS = RHS(___)
nargoutchk(0, 1);

% RHS(ROD, T, K, Q, F1)
if nargin < 6 || isempty(options)
  options = struct();
end



%% Algorithm

% Calculate generalized strain forces Qc
% IDM(ROD, T, K, Q, F1, OPTIONS)
F0Qc = cosseroots.dynamics.idm( ...
    rod ...
  , t ...
  , k, q ...
  , F1 ...
);

dqds = -F0Qc(7:end);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
