function r = residual(refi1, refi2, posi, roti, veci, posj, rotj, vecj)%#codegen
%% RESIDUAL Intermediate geometric constraint: perpendicular type 2
%
% RESIDUAL(REFI1, REFI2, POSI, ROTI, VECI, POSJ, ROTJ, VECJ) calculates the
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
%   R                       2x1 vector of constraint residual i.e., of deviation
%                           of perpendicularity of vector D with respect to REF1
%                           and REF2. In essence, the entries are the result of
%                           the dot-product of (VEC, REF1) and (VEC, REF2)
%
% See also:
%   CONSTRAINT.INTERMEDIATE.PT2.JACOBIAN CONSTRAINT.BASIC.DP2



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
%       * Rename to `residual`
%   2020-12-03
%       * Move into separate package `mechanics.constraint.intermediate`
%   2020-11-14
%       * Initial release



%% Parse arguments

% RESIDUAL(REFI1, REFI2, POSI, ROTI, VECI, POSJ, ROTJ, VECJ)
% RESIDUAL(AI, BI, RI, AI, SI, RJ, AJ, SJ)
narginchk(8, 8);
% RESIDUAL(...)
% R = RESIDUAL(...);
nargoutchk(0, 1);



%% Algorithm

r = [ ...
  ... % BASIC.DP2.RESIDUAL(REFI, POSI, ROTI, VECI, POSJ, ROTJ, VECJ, DIST)
  constraint.basic.dp2.residual(refi1, posi, roti, veci, posj, rotj, vecj, 0) ; ...
  ... % 
  ... % BASIC.DP2.RESIDUAL(REFI, POSI, ROTI, VECI, POSJ, ROTJ, VECJ, DIST)
  constraint.basic.dp2.residual(refi2, posi, roti, veci, posj, rotj, vecj, 0) ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header
