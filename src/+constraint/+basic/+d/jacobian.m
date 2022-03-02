function [jaci, jacj] = jacobian(posi, roti, veci, posj, rotj, vecj, dist)%#codegen
%% JACOBIAN Distance between two points on two different bodies
%
% [JACI, JAC] = JACOBIAN(POSI, ROTI, VECI, POSJ, ROTJ, VECJ) calculates the
% distance D between points P and Q where P is defined on body I such that P =
% POSI + ROTI * VECI and Q defined on body J such that Q = POSJ + ROTJ * VECJ.
%
% [JACI, JACJ] JACOBIAN(POSI, ROTI, VECI, POSJ, ROTJ, VECJ, DIST) enforces
% distance between point P and Q to be DIST.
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
%   JACI                    1x3 vector of the distance constraint Jacobian on
%                           body I.
%
%   JACJ                    1x3 vector of the distance constraint Jacobian on
%                           body J.
%
% See also:
%   CONSTRAINT.BASIC.D.RESIDUAL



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
%   2021-01-26
%       * Fix dimensions for successful horzcat
%   2020-12-18
%       * Initial release



%% Parse arguments

% JACOBIAN(POSI, ROTI, VECI, POSJ, ROTJ, VECJ)
% JACOBIAN(POSI, ROTI, VECI, POSJ, ROTJ, VECJ, DIST)
% JACOBIAN(RI, AI, SI, RJ, AJ, SJ)
% JACOBIAN(RI, AI, SI, RJ, AJ, SJ, F)
narginchk(6, 7);
% [JACI, JACJ] = JACOBIAN(...)
nargoutchk(2, 2);

% Constraint value of reference defaults to 0
if nargin < 7 || isempty(dist)
  dist = 0;
  
end



%% Algorithm

% Determine distance vector between Pi and Qi
dij = permute(posj + rotj * vecj - posi - roti * veci, [2, 1]);

e3 = eye(3);

jaci = 2 * dij * [ ...
    -e3 ...
  , -vec2skew(roti * veci) ...
];

jacj = 2 * dij * [ ...
    +e3 ...
  , +vec2skew(rotj * vecj) ...
];



end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header
