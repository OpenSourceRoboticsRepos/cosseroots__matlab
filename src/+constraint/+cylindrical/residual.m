function r = residual(refi1, refi2, refjtr, posi, roti, veci, posj, rotj, vecj)%#codegen
%% RESIDUAL Constraint residual of a cylindrical joint
%
% RESIDUAL(REFI1, REFI2, REFJTR, POSI, ROTI, VECI, POSJ, ROTJ, VECJ) calculates
% the constraint residual of a cylindrical joint. It enforces that vector VECC
% is perpendicular to the plane defined through REFI1 and REFI2 and that the
% vector D = Q - P is perpendicular to the same plane. Point P is defined on
% body I as P = POSI + ROTI * VECI and point Q is defined on body J as Q = POSJ
% + ROTJ * VECJ.
%
% Inputs:
%
%   REFI1                   3x1 vector on body I spanning the plane.
%
%   REFI2                   3x1 vector of body I spanning the plane.
%
%   REFJTR                  3x1 vector of axis of translation and of revolution
%                           of body J.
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
%   R                       4x1 vector of constraint residuals i.e., the 2x1
%                           deviation of the perpendicularity of axis of
%                           rotation VECI on body I and the 2x1 deviation of the
%                           perpendicularity of the joint conncting vector D.
%
% See also
%   CONSTRAINT.CYLINDRICAL.JACOBIAN CONSTRAINT.INTERMEDIATE.PT1
%   CONSTRAINT.INTERMEDIATE.PT2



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
%   2020-12-10
%       * Fix call to now-packaged `pt1` and `pt2`
%   2020-12-03
%       * Move into standalone package `constraint.cylindricaljoint`
%       * Rename to `residual`
%   2020-11-14
%       * Initial release



%% Parse arguments

% RESIDUAL(REFI1, REFI2, REFJTR, POSI, ROTI, VECI, POSJ, ROTJ, VECJ)
narginchk(9, 9);
% RESIDUAL(...)
% R = RESIDUAL(...)
nargoutchk(0, 1);



%% Algorithm

r = [ ...
  ... % Ensure vector REFJTR is perpendicular to plane of REFI1 and REFI2
  ... % PT1.RESIDUAL(REFI1, REFI2, VECC, ROTI, ROTJ)
  constraint.intermediate.pt1.residual(refi1, refi2, refjtr, roti, rotj) ; ...
  ... % 
  ... % Enforce connection between body I and body J is perpendicular to plane
  ... % of REFI1 and REFI2
  ... % PT2.RESIDUAL(REFI1, REFI2, POSI, ROTI, VECI, POSJ, ROTJ, VECJ)
  constraint.intermediate.pt2.residual(refi1, refi2, posi, roti, veci, posj, rotj, vecj) ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header
