function r = residual(refi1, refi2, refjr, posi, roti, veci, posj, rotj, vecj)%#codegen
%% RESIDUAL Constraint residual of a revolute joint
%
% RESIDUAL(REFI1, REFI2, REFJR, POSI, ROTI, VECI, POSJ, ROTJ, VECJ) calculates
% the constraintr residual of a revolute joint. It enforces the vector D = Q - P
% to vanish and the axis of rotation of body J to be perpendicular to the plane
% spanned by REFI1 and REFI2, the joint's plane of rotation. Point P is defined
% on body I as P = POSI + ROTI * VECI and point Q is defined on body J as Q =
% POSJ + ROTJ * VECJ.
%
% Inputs:
%
%   REFI1                   3x1 vector on body I spanning the plane.
%
%   REFI2                   3x1 vector of body I spanning the plane.
%
%   REFJR                   3x1 vector of axis of revolution of body J.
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
%   R                       5x1 vector of constraint residuals i.e., the 3x1
%                           deviation of the location of body J with respect to
%                           body I's joint location and the 2x1 vector of
%                           deviation of perpendicularity of body J's rotation
%                           axis with respect to the
%
% See also
%   CONSTRAINT.REVOLUTE.JACOBIAN CONSTRAINT.SPHERICAL
%   CONSTRAINT.INTERMEDIATE.PT1



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-02
% Changelog:
%   2022-03-02
%       * Update H1 documentation format
%   2021-03-01
%       * Move into generic `constraint` package
%       * Remove suffix `joint` from package name
%   2020-12-28
%       * Move into package for `spatial` mechanics
%   2020-12-03
%       * Move into standalone package `mechanics.constraint.revolutejoint`
%       * Rename to `residual`
%       * Fix H1 documentation on size of output `R`
%   2020-11-14
%       * Initial release



%% Parse arguments

% RESIDUAL(REFI1, REFI2, REFJR, POSI, ROTI, VECI, POSJ, ROTJ, VECJ)
narginchk(9, 9);
% RESIDUAL(...)
% R = RESIDUAL(...)
nargoutchk(0, 1);



%% Algorithm


r = [ ...
  ... % Ensure joint locations coincide
  ... % SPHERICAL.RESIDUAL(POSI, ROTI, VECI, POSJ, ROTJ, VECJ)
  constraint.spherical.residual(posi, roti, veci, posj, rotj, vecj) ; ...
  ... % 
  ... % Ensure the axis of revolution REFJR is perpendicular to the plane of
  ... % REFI1 and REFI2
  ... % INTERMEDIATE.PT1.RESIDUAL(REFI1, REFI2, REFJR, ROTI, ROTJ)
  constraint.intermediate.pt1.residual(refi1, refi2, refjr, roti, rotj) ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header
