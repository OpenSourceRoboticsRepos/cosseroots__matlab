function [jaci, jacj] = jacobian(refi1, refi2, refjtr, posi, roti, veci, posj, rotj, vecj)%#codegen
%% JACOBIAN Jacobian of a cylindrical joint constraint.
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
%   JACI                    4x6 matrix of constraint jacobian on body I.
%
%   JACJ                    4x6 matrix of constraint jacobian on body J.
%
% See also:
%   CONSTRAINT.CYLINDRICAL.RESIDUAL CONSTRAINT.INTERMEDIATE.PT1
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
%       * Fix call to now-packaged `pt1` and `pt2` jacobians
%   2020-12-05
%       * Initial release



%% Parse arguments

% JACOBIAN(REFI1, REFI2, REFJTR, POSI, ROTI, VECI, POSJ, ROTJ, VECJ)
narginchk(9, 9);
% [JACI, JACJ] = JACOBIAN(...)
nargoutchk(2, 2);



%% Calculate jacobian

% Ensure vector REFJTR is perpendicular to plane of REFI1 and REFI2
% PT1.JACOBIAN(REFI1, REFI2, VECC, ROTI, ROTJ)
[jaci_pt1, jacj_pt1] = constraint.intermediate.pt1.jacobian(refi1, refi2, refjtr, roti, rotj);

% Enforce connection between body I and body J is perpendicular to plane of
% REFI1 and REFI2
% PT2.JACOBIAN(REFI1, REFI2, POSI, ROTI, VECI, POSJ, ROTJ, VECJ)
[jaci_pt2, jacj_pt2] = constraint.intermediate.pt2.jacobian(refi1, refi2, posi, roti, veci, posj, rotj, vecj);

% Build jacobian on body I
jaci = [ jaci_pt1 ; jaci_pt2 ];

% Build jacobian on body J
jacj = [ jacj_pt1 ; jacj_pt2 ];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header
