function r = residual(posi, roti, veci, posj, rotj, vecj)%#codegen
%% RESIDUAL Constraint residual of a fixed joint
%
% RESIDUAL(POSI, ROTI, VECI, POSJ, ROTJ, VECJ) calculates the constraint
% residual of a fixed joint. It enforces vector D = Q - P to vanish and all
% directors to be collinear. Point P is defined on body I as P = POSI + ROTI *
% VECI and point Q is defined on body J as Q = POSJ + ROTJ * VECJ.
%
% Inputs:
%
%   POSI                    3x1 vector of position of body I.
%
%   ROTI                    3x3 orientation matrix of body I.
%
%   VECI                    3x1 vector of position of constraint on body I.
%
%   POSJ                    3x1 vector of position of body J.
%
%   ROTJ                    3x3 orientation matrix of body J.
%
%   VECJ                    3x1 vector of position of constraint on body J.
%
% Outputs:
%
%   R                       6x1 vector of constraint residual i.e., 3x1 distance
%                           of point Q along the three spatial axes X and Y; and
%                           3x1 scalar of angular displacement of ROTJ wrt ROTI.
%                           The result can be interpreted as the rotation vector
%                           (with encoded magnitude) to turn ROTJ onto ROTI.
%
% See also:
%   CONSTRAINT.FIXED.JACOBIAN CONSTRAINT.BASIC.DP1 CONSTRAINT.HINGE



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-02
% Changelog:
%   2022-03-02
%       * Update H1 documentation format
%   2021-12-14
%       * Remove generalization for planar and spatial case and only support
%       spatial/3D case
%   2021-03-08
%       * Initial release from `constraint.fixedplanar.residual` and
%       `constraint.fixedspatial.residual`



%% Parse arguments

% RESIDUAL(POSI, ROTI, VECI, POSJ, ROTJ, VECJ)
% RESIDUAL(RI, AI, SI, RJ, AJ, SJ)
narginchk(6, 6);
% RESIDUAL(POSI, ROTI, VECI, POSJ, ROTJ, VECJ)
% R = RESIDUAL(POSI, ROTI, VECI, POSJ, ROTJ, VECJ)
nargoutchk(0, 1);



%% Algorithm

% Rotate from body J into body I and determine the rotation vector
% representation of this rotation matrix
vr = rotm2rotv(transpose(roti) * rotj);
% The rotation vector's last entry is the amount of rotation, so to measure the
% rotation error, we first "de-normalize" the rotation vector and then use it as
% error between the two rotation matrices
vr = vr([2, 3, 4]) * vr(1);

r = [ ...
  ... % Ensure X, Y, and Z coordinates are equal
  ... % SPHERICAL.RESIDUAL(POSI, ROTI, VECI, POSJ, ROTJ, VECJ)
  constraint.spherical.residual(posi, roti, veci, posj, rotj, vecj) ; ...
  ... % 
  ... % Ensure relative orientation between both bodies is zero
  vr(:) ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header
