function [jaci, jacj] = jacobian(refi, posi, roti, veci, posj, rotj, vecj, dotp)%#codegen
%% JACOBIAN Dot product of a vector of a body and a vector between two bodies
%
% JACOBIAN(REFI, POSI, ROTI, VECI, POSJ, ROTJ, VECJ) calculates the constraint
% residual of the perpendicularity of vectors D and REFI. The vector D is
% defined to connect point P on body I with point Q on body J such that D = Q -
% P where P = POSI + ROTI * VECI and Q = POSJ + ROTJ * VECJ.
%
% JACOBIAN(REFI, POSI, ROTI, VECI, POSJ, ROTJ, VECJ, DOTP) enforces the dot
% product between D and REFI to be DOTP.
%
% Inputs:
%
%   REFI                    3x1 vector on body I that is reference for
%                           perpendicularity.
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
%   DOTP                    Scalar value of the dot product between vector REFI
%                           and the vector connecting CONI and CONJ in world
%                           coordinates. Default: 0 (i.e., perpendicularity).
%
% Outputs:
%
%   JACI                    1x6 vector of the dot-product type-2 constraint
%                           Jacobian on body I.
%
%   JACJ                    1x6 vector of the dot-product type-2 constraint
%                           Jacobian on body J.
%
% See also
%   CONSTRAINT.BASIC.DP2.RESIDUAL



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-02
% Changelog:
%   2022-03-02
%       * Update H1 documentation format
%   2021-12-14
%       * Remove generalization for planar and spatial case and only support
%       spatial/3D case
%   2021-04-09
%       * Change internal variable names to more meaningful names.
%   2021-03-01
%       * Generalize for planar/2D and spatial/3D case
%   2020-12-18
%       * Initial release



%% Parse arguments

% JACOBIAN(REFI, POSI, ROTI, VECI, POSJ, ROTJ, VECJ)
% JACOBIAN(REFI, POSI, ROTI, VECI, POSJ, ROTJ, VECJ, DIST)
narginchk(7, 8);
% [JACI, JACJ] = JACOBIAN(...)
nargoutchk(2, 2);

% Constraint value of reference defaults to 0
if nargin < 8 || isempty(dotp)
  dotp = 0;
  
end



%% Algorithm

roti_refi = roti * refi;
roti_refi_t = permute(roti_refi, [2, 1]);

vecj0 = rotj * vecj;

jaci = [ ...
    -roti_refi_t ...
  , -permute(posj + vecj0 - posi, [2, 1]) * vec2skew(roti_refi) ...
];

jacj = [ ...
    +roti_refi_t ...
  , +roti_refi_t * vec2skew(vecj0) ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header
