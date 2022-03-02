function r = residual(refi1, refi2, vecc, roti, rotj)%#codegen
%% RESIDUAL Intermediate geometric constraint: perpendicular type 1
%
% RESIDUAL(REFI1, REFI2, VECC, ROTI, ROTJ) calculates the error of
% perpendicularity of vector VECC from the plane defined through vectors REF1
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
%   R                       2x1 vector of constraint residual i.e., of deviation
%                           of perpendicularity of vector VEC with respect to
%                           REFI1 and REFI2. In essence, the entries are the
%                           result of the dot-product of (VEC, REFI1) and (VEC,
%                           REFI2)
%
% See also:
%   CONSTRAINT.INTERMEDIATE.PT1.JACOBIAN CONSTRAINT.BASIC.DP1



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
%       * Rename to `residual`
%   2020-12-03
%       * Move into separate package `mechanics.constraint.intermediate`
%   2020-11-14
%       * Initial release



%% Parse arguments

% RESIDUAL(REFI1, REFI2, VECC, ROTI, ROTJ)
% RESIDUAL(AI, BI, AI, AJ, CJ)
narginchk(5, 5);
% RESIDUAL()
% R = RESIDUAL(...);
nargoutchk(0, 1);



%% Algorithm

r = [ ...
  ... %.BASIC.DP1.RESIDUAL(ROTI, VECI, ROTJ, VECJ, DOTP)
  constraint.basic.dp1.residual(roti, refi1, rotj, vecc, 0) ;  ...
  ... % 
  ... % BASIC.DP1.RESIDUAL(ROTI, VECI, ROTJ, VECJ, DOTP)
  constraint.basic.dp1.residual(roti, refi2, rotj, vecc, 0) ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header
