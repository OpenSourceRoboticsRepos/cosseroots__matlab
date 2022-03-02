function [jaci, jacj] = jacobian(refi1, refi2, vecc, roti, rotj)%#codegen
%% JACOBIAN Intermediate geometric constraint: perpendicular type 1
%
% [JACI, JACJ] = JACOBIAN(REFI1, REFI2, VECC, ROTI, ROTJ) calculates the error
% of perpendicularity of vector VECC from the plane defined through vectors REF1
% and REF2.
%
% Inputs:
%
%   REFI1                   3x1 vector being the first base vector spanning the
%                           plane on body I.
%
%   REFI2                   3x1 vector being the second base vector spanning the
%                           plane on body I.
%
%   VECC                    3x1 vector that should be perpendicular to the plane
%                           spanned by REFI1 and REFI2.
%
%   ROTI                    3x3 orientation matrix of body I.
%
%   ROTJ                    3x3 orientation matrix of body J.
%
% Outputs:
%
%   JACI                    2x6 array of the perpendicular type-1 constraint
%                           Jacobian on body I.
%
%   JACJ                    2x6 array of the perpendicular type-1 constraint
%                           Jacobian on body J.
%
% See also:
%   CONSTRAINT.INTERMEDIATE.PT1.RESIDUAL CONSTRAINT.BASIC.DP1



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
%       * Move into own subpackage `mechanics.consraint.intermedia.pt1`
%       * Rename to `jacobian`
%   2020-12-07
%       * Initial release



%% Parse arguments

% JACOBIAN(REFI1, REFI2, VECC, ROTI, ROTJ)
% JACOBIAN(AI, BI, AI, AJ, CJ)
narginchk(5, 5);
% [JACI, JACJ] = JACOBIAN(...);
nargoutchk(2, 2);



%% Algorithm

% BASIC.DP1.JACOBIAN(ROTI, VECI, ROTJ, VECJ, DOTP)
[jaci_refi1, jacj_refi1] = constraint.basic.dp1.jacobian(roti, refi1, rotj, vecc, 0);

% BASIC.DP1.JACOBIAN(ROTI, VECI, ROTJ, VECJ, DOTP)
[jaci_refi2, jacj_refi2] = constraint.basic.dp1.jacobian(roti, refi2, rotj, vecc, 0);

% Build jacobian on body I
jaci = [ jaci_refi1 ; jaci_refi2 ];

% Build jacobian on body J
jacj = [ jacj_refi1 ; jacj_refi2 ];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header
