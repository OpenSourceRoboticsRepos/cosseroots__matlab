function r = residual(refi, posi, roti, veci, posj, rotj, vecj, dotp)%#codegen
%% RESIDUAL Dot product of a vector of a body and a vector between two bodies
%
% RESIDUAL(REFI, POSI, ROTI, VECI, POSJ, ROTJ, VECJ) calculates the constraint
% residual of the perpendicularity of vectors D and REFI. The vector D is
% defined to connect point P on body I with point Q on body J such that D = Q -
% P where P = POSI + ROTI * VECI and Q = POSJ + ROTJ * VECJ.
%
% RESIDUAL(REFI, POSI, ROTI, VECI, POSJ, ROTJ, VECJ, DOTP) enforces the dot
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
%                           coordinates.
%                           efault: 0 (i.e., perpendicularity).
%
% Outputs:
%
%   R                       1x1 scalar constraint residual i.e., deviation of
%                           dot product between D and REFI with respect to DOTP.
%
% See also
%   DOT CONSTRAINT.BASIC.DP2.JACOBIAN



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
%   2020-12-18
%       * Initial release



%% Parse arguments

% RESIDUAL(REFI, POSI, ROTI, VECI, POSJ, ROTJ, VECJ)
% RESIDUAL(REFI, POSI, ROTI, VECI, POSJ, ROTJ, VECJ, DIST)
narginchk(7, 8);
% RESIDUAL(...)
% R = RESIDUAL(...)
nargoutchk(0, 1);

% Constraint value of reference defaults to 0
if nargin < 8 || isempty(dotp)
  dotp = 0;
  
end



%% Algorithm

r = dot(roti * refi, posj + rotj * vecj - posi - roti * veci) - dotp;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header
