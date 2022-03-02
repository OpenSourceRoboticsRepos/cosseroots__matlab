function r = residual(posi, roti, veci, posj, rotj, vecj, dist)%#codegen
%% RESIDUAL Distance between two points on two different bodies
%
% RESIDUAL(POSI, ROTI, VECI, POSJ, ROTJ, VECJ) calculates the distance D between
% points P and Q where P is defined on body I such that P = POSI + ROTI * VECI
% and Q defined on body J such that Q = POSJ + ROTJ * VECJ.
%
% RESIDUAL(POSI, ROTI, VECI, POSJ, ROTJ, VECJ, DIST) enforces distance between
% point P and Q to be DIST.
%
% Inputs:
%
%   CORD                    3x1 coordinate selecting vector.
%
%   POSI                    3x1 position vector of body I.
%
%   ROTI                    3x3 orientation matrix of body I.
%
%   VECI                    3x1 position vector of constraint on body I.
%
%   POSJ                    3x1 position vector of body J.
%
%   ROTJ                    3x3 orientation matrix of body J.
%
%   VECJ                    3x1 position vector of constraint on body J.
%
%   DIST                    Scalar distance to enforce between points P and Q.
%                           Default: 0.
%
% Outputs:
%
%   R                       1x1 scalar constraint residual i.e., deviation of
%                           distance D from its desired distance DIST.
%
% See also:
%   DOT CONSTRAINT.BASIC.D.JACOBIAN



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-02
% Changelog:
%   2022-03-02
%       * Update H1 documentation format
%   2021-12-14
%       * Remove generalization for planar and spatial case and only support
%       spatial/3D case
%   2021-04-19
%       * Fix not squaring reference value for residual
%   2020-12-09
%       * Move into own subpackage `mechanics.consraint.basic.d`
%       * Rename to `residual`
%   2020-11-14
%       * Initial release



%% Parse arguments

% RESIDUAL(POSI, ROTI, VECI, POSJ, ROTJ, VECJ)
% RESIDUAL(POSI, ROTI, VECI, POSJ, ROTJ, VECJ, DIST)
% RESIDUAL(RI, AI, SI, RJ, AJ, SJ)
% RESIDUAL(RI, AI, SI, RJ, AJ, SJ, F)
narginchk(6, 7);
% RESIDUAL(...)
% R = RESIDUAL(...)
nargoutchk(0, 1);

% Constraint value of reference defaults to 0
if nargin < 7 || isempty(dist)
  dist = 0;
  
end



%% Algorithm

% Determine distance vector between Pi and Qi
dij = posj + rotj * vecj - posi - roti * veci;

% And constraint residual
r = dot(dij, dij) - dist * dist;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header
