function r = residual(refi1, refi2, refjt, refj2, posi, roti, veci, posj, rotj, vecj, dotp)%#codegen
%% RESIDUAL Constraint residual of a translational joint
%
% RESIDUAL(REFI1, REFI2, REFJT, REFJ2, POSI, ROTI, VECI, POSJ, ROTJ, VECJ)
% calculates the constraint residual of a translational joint. It enforces
% vector VECC is perpendicular to the plane defined through REFI1 and REFI2. It
% enforces the vector D = Q - P is perpendicular to the same plane. Point P is
% defined on body I as P = POSI + ROTI * VECI and point Q is defined on body J
% as Q = POSJ + ROTJ * VECJ. It enforces that the dot product of REFI1 and REFJ2
% equals DOTP. Assuming DOTP is 0 (default!), then REFI1 and REFJ2 are
% perpendicular.
%
% RESIDUAL(REFI1, REFI2, REFJT, REFJ2, POSI, ROTI, VECI, POSJ, ROTJ, VECJ, DOTP)
% enforces the dot product between REFI1 and REFJ2 to be equal to DOTP. This
% allows for relative orientation of the two adjoined bodies.
%
% Inputs:
%
%   REFI1                   3x1 vector of body I spanning the plane.
%
%   REFI2                   3x1 vector of body I spanning the plane.
%
%   REFJT                   3x1 vector of axis of translation of body J.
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
%   R                       5x1 vector of constraint residuals i.e., the 4x1
%                           deviation from the cylindrical joint and the 1x1
%                           scalar deviation of the angle between the two
%                           primary plane axes of body I and body J,
%                           respectively
%
% See also
%   CONSTRAINT.TRANSLATIONAL.JACOBIAN CONSTRAINT.CYLINDRICAL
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
%       * Fix call to now-packaged `dp1` residual
%       * Fix H1 documentation
%   2020-12-03
%       * Move into standalone package `mechanics.constraint.translationaljoint`
%       * Rename to `residual`
%       * Fix H1 documentation on size of output `R`
%   2020-11-14
%       * Initial release



%% Parse arguments

% RESIDUAL(REFI1, REFI2, REFJT, REFJ2, POSI, ROTI, VECI, POSJ, ROTJ, VECJ)
% RESIDUAL(REFI1, REFI2, REFJT, REFJ2, POSI, ROTI, VECI, POSJ, ROTJ, VECJ, DOTP)
narginchk(10, 11);
% RESIDUAL(...)
% R = RESIDUAL(...)
nargoutchk(0, 1);

% By default, REFI1 and REFJ2 are collinear thus their dot product must equal 0.
if nargin < 11 || isempty(dotp)
  dotp = 0;
  
end



%% Algorithm


r = [ ...
  ... % A translational joint is just a cylindrical joint with an additional
  ... % constraint
  ... % CYLINDRICAL.RESIDUAL(REFI1, REFI2, VECC, POSI, ROTI, VECI, POSJ, ROTJ, VECJ)
  constraint.cylindrical.residual(refi1, refi2, refjt, posi, roti, veci, posj, rotj, vecj) ; ...
  ... %
  ... % Ensure REFI1 and REFJ2 are at a given angle (by default perpendicular)
  ... % BASIC.DP1.RESIDUAL(ROTI, VECI, ROTJ, VECJ, DOTP)
  constraint.basic.dp1.residual(roti, refi1, rotj, refj2, dotp) ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header
