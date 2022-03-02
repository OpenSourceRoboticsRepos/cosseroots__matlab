function [jaci, jacj] = jacobian(refi1, refi2, refjr, posi, roti, veci, posj, rotj, vecj)
%% JACOBIAN Jacobian of a revolute joint constraint.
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
%   JACI                    3x6 matrix of constraint jacobian on body I.
%
%   JACJ                    3x6 matrix of constraint jacobian on body J.
%
% See also:
%   CONSTRAINT.REVOLUTE.RESIDUAL CONSTRAINT.SPHERICAL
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
%   2020-12-10
%       * Fix H1 documentation
%   2020-12-03
%       * Initial release



%% Parse arguments

% JACOBIAN(REFI1, REFI2, REFJR, POSI, ROTI, VECI, POSJ, ROTJ, VECJ)
narginchk(9, 9);
% [JACI, JACJ] = JACOBIAN(...)
nargoutchk(2, 2);



%% Algorithm

% Ensure joint locations coincide
% SPHERICAL.JACOBIAN(POSI, ROTI, VECI, POSJ, ROTJ, VECJ)
[jaci_sj, jacj_sj] = constraint.spherical.jacobian(posi, roti, veci, posj, rotj, vecj);

% Ensure the axis of revolution REFJR is perpendicular to the plane of REFI1 and
% REFI2
% PT1.JACOBIAN(REFI1, REFI2, REFJR, ROTI, ROTJ)
[jaci_pt1, jacj_pt1] = constraint.intermediate.pt1.jacobian(refi1, refi2, refjr, roti, rotj);

% Build jacobian on body I
jaci = [ jaci_sj ; jaci_pt1 ];

% Build jacobian on body J
jacj = [ jacj_sj ; jacj_pt1 ];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header
