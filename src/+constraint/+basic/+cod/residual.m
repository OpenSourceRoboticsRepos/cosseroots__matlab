function r = residual(cord, posi, roti, veci, posj, rotj, vecj, dist)%#codegen
%% RESIDUAL Difference between coordinates of two bodies
%
% RESIDUAL(CORD, POSI, ROTI, VECI, POSJ, ROTJ, VECJ) determines the difference
% of point P and Q with respect to coordinate C. Point P is defined on body I as
% P = POSI + ROTI * VECI and point Q is defined on body J as Q = POSJ + ROTJ *
% VECJ.
%
% RESIDUAL(CORD, POSI, ROTI, VECI, POSJ, ROTJ, VECJ, DIST) enforces the
% coordinate distance between P and Q to be DIST.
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
%   DIST                    Scalar distance that the respective coordinate
%                           should attain.
%                           Default: 0.
%
% Outputs:
%
%   R                       1x1 scalar constraint residual i.e., deviation of
%                           coordinate distance of P and Q from its desired
%                           distance DIST.
%
% See also:
%   DOT CONSTRAINT.BASIC.COD.JACOBIAN



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-02
% Changelog:
%   2022-03-02
%       * Update H1 documentation format
%   2021-12-14
%       * Remove generalization for planar and spatial case and only support
%       spatial/3D case
%   2021-03-01
%       * Generalize for planar/2D and spatial/3D case
%   2020-12-09
%       * Move into own subpackage `mechanics.consraint.basic.cod`
%       * Rename to `residual`
%   2020-11-14
%       * Initial release



%% Parse arguments

% RESIDUAL(CORD, POSI, ROTI, VECI, POSJ, ROTJ, VECJ)
% RESIDUAL(CORD, POSI, ROTI, VECI, POSJ, ROTJ, VECJ, DIST)
% RESIDUAL(C, RJ, AJ, SJ, RI, AI, SI)
% RESIDUAL(C, RJ, AJ, SJ, RI, AI, SI, F)
narginchk(7, 8);
% RESIDUAL(...);
% R = RESIDUAL(...)
nargoutchk(0, 1);

% Constraint value of reference defaults to 0
if nargin < 8 || isempty(dist)
  dist = 0;
  
end



%% Algorithm

% Distance vector
dij = posj + rotj * vecj - posi - roti * veci;

% Set length of distance vector equal to the external value
r = dot(cord, dij) - dist;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header
