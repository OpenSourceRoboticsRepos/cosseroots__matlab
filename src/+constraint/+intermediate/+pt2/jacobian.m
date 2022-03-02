function [jaci, jacj] = jacobian(refi1, refi2, posi, roti, veci, posj, rotj, vecj)%#codegen
%% JACOBIAN Intermediate geometric constraint: perpendicular type 2
%
% JACOBIAN(REFI1, REFI2, POSI, ROTI, VECI, POSJ, ROTJ, VECJ) calculates the
% error of perpendicularity or vector D with respect to the plane spanned by
% REFI1 and REFI2. Vector D is the distance vector between points P and Q. Point
% P is defined on body I as P = POSI + ROTI * VECI and point Q is defined on
% body J as Q = POSJ + ROTJ * VECJ.
%
% A vector from preceding body to suceeding body remains perpendicular to a
% plane defined by two vectors on the preceding body.
%
% Inputs:
%
%   REFI1                   3x1 vector on body I spanning the plane.
%
%   REFI2                   3x1 vector of body I spanning the plane.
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
% Outputs:
%
%   JACI                    2x6 matrix of the perpendicular type-1 constraint
%                           Jacobian on body I.
%
%   JACJ                    2x6 matrix of the perpendicular type-1 constraint
%                           Jacobian on body J.
%
% See also:
%   CONSTRAINT.INTERMEDIATE.PT2.RESIDUAL CONSTRAINT.BASIC.DP2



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
%       * Move into generic `constraint` package
%   2020-12-28
%       * Move into package for `spatial` mechanics
%   2020-12-09
%       * Move into own subpackage `mechanics.consraint.intermedia.pt2`
%       * Rename to `jacobian`
%   2020-12-07
%       * Initial release



%% Parse arguments

% JACOBIAN(REFI1, REFI2, POSI, ROTI, VECI, POSJ, ROTJ, VECJ)
% JACOBIAN(AI, BI, RI, AI, SI, RJ, AJ, SJ)
narginchk(8, 8);
% [JACI, JACJ] = JACOBIAN(...);
nargoutchk(2, 2);



%% Algorithm

% BASIC.DP2.JACOBIAN(REFI, POSI, ROTI, VECI, POSJ, ROTJ, VECJ, DIST)
[jaci_refi1, jacj_refi1] = constraint.basic.dp2.jacobian(refi1, posi, roti, veci, posj, rotj, vecj, 0);

% BASIC.DP2.JACOBIAN(REFI, POSI, ROTI, VECI, POSJ, ROTJ, VECJ, DIST)
[jaci_refi2, jacj_refi2] = constraint.basic.dp2.jacobian(refi2, posi, roti, veci, posj, rotj, vecj, 0);

% Build jacobian on body I
jaci = [ jaci_refi1 ; jaci_refi2 ];

% Build jacobian on body J
jacj = [ jacj_refi1 ; jacj_refi2 ];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header
