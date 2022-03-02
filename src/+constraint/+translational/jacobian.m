function [jaci, jacj] = jacobian(refi1, refi2, refjt, refj2, posi, roti, veci, posj, rotj, vecj, dotp)%#codegen
%% JACOBIAN Jacobian of a translational joint constraint.
%
% Inputs:
%
%   REFI1                   3x1 vector of body I spanning the plane.
%
%   REFI2                   3x1 vector of body I spanning the plane.
%
%   REFJT                   3x1 vector of axis of translation and of revolution
%                           of body J.
%
%   REFJ2                   3x1 vector of body J that is used for enforcing
%                           fixed orientation of body J with respect to body I.
%                           Is used to calculate the dot product with REFI1.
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
%   JACI                    5x6 matrix of constraint jacobian on body I.
%
%   JACJ                    5x6 matrix of constraint jacobian on body J.
%
% See also:
%   CONSTRAINT.TRANSLATIONAL.RESIDUAL CONSTRAINT.CYLINDRICAL
%   CONSTRAINT.BASIC.DP1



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
%       * Fix call to now-packaged `dp1` jacobian
%   2020-12-04
%       * Initial release



%% Parse arguments

% JACOBIAN(REFI1, REFI2, REFJT, REFJ2, POSI, ROTI, VECI, POSJ, ROTJ, VECJ)
% JACOBIAN(REFI1, REFI2, REFJT, REFJ2, POSI, ROTI, VECI, POSJ, ROTJ, VECJ, DOTP)
narginchk(10, 11);
% [JACI, JACJ] = JACOBIAN(...)
nargoutchk(2, 2);

% By default, REFI1 and REFJ2 are collinear thus their dot product must equal 0.
if nargin < 11 || isempty(dotp)
  dotp = 0;
  
end



%% Algorithm

% A translational joint is just a cylindrical joint with an additional
% constraint
% CYLINDRICAL.JACOBIAN(REFI1, REFI2, VECC, POSI, ROTI, VECI, POSJ, ROTJ, VECJ)
[jaci_cj, jacj_cj] = constraint.cylindrical.jacobian(refi1, refi2, refjt, posi, roti, veci, posj, rotj, vecj);

% Ensure REFI1 and REFJ2 are at a given angle (by default perpendicular)
% BASIC.DP1.JACOBIAN(VECI, ROTI, VECJ, ROTJ, DOTP)
[jaci_dp1, jacj_dp1] = constraint.basic.dp1.jacobian(roti, refi1, rotj, refj2, dotp);

% Build jacobian on body I
jaci = [ jaci_cj ; jaci_dp1 ];

% Build jacobian on body J
jacj = [ jacj_cj ; jacj_dp1 ];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header
