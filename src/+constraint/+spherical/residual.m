function r = residual(posi, roti, veci, posj, rotj, vecj)%#codegen
%% RESIDUAL Constraint residual of a spherical joint
%
% RESIDUAL(POSI, ROTI, VECI, POSJ, ROTJ, VECJ) calculates the constraint
% residual of a spherical joint. It enforces vector D = Q - P to vanish. Point P
% is defined on body I as P = POSI + ROTI * VECI and point Q is defined on body
% J as Q = POSJ + ROTJ * VECJ.
%
% Inputs:
%
%   POSI                    3x1 vector of position of body I.
%
%   ROTI                    3x3 orientation matrix of body I.
%
%   VECI                    3x1 vector of position of constraint on body I.
%
%   POJ                     3x1 vector of position of body J.
%
%   ROTJ                    3x3 orientation matrix of body J.
%
%   VECJ                    3x1 vector of position of constraint on body J.
%
% Outputs:
%
%   R                       3x1 vector of constraint residual i.e., distance of
%                           point Q along the three spatial axes X, Y, and Z.
%
% See also:
%   CONSTRAINT.SPHERICAL.JACOBIAN CONSTRAINT.BASIC.COD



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
%       * Fix call to now-packaged `cod` residual
%   2020-12-03
%       * Move into standalone package `mechanics.constraint.sphericaljoint`
%       * Rename to `residual`
%   2020-11-14
%       * Initial release



%% Parse arguments

% RESIDUAL(POSI, ROTI, VECI, POSJ, ROTJ, VECJ)
% RESIDUAL(RI, AI, SI, RJ, AJ, SJ)
narginchk(6, 6);
% RESIDUAL(POSI, ROTI, VECI, POSJ, ROTJ, VECJ)
% R = RESIDUAL(POSI, ROTI, VECI, POSJ, ROTJ, VECJ)
nargoutchk(0, 1);



%% Algorithm

persistent ex ey ez
if isempty(ex)
  ex = [1.0; 0.0; 0.0];
  ey = [0.0; 1.0; 0.0];
  ez = [0.0; 0.0; 1.0];
  
end

r = [ ...
  ... % Distance along the X-axis to be zero
  ... % BASIC.COD.RESIDUAL(CORD, POSI, ROTI, VECI, POSJ, ROTJ, VECJ, DIST)
  constraint.basic.cod.residual(ex, posi, roti, veci, posj, rotj, vecj, 0) ; ...
  ... % 
  ... % Distance along the Y-axis to be zero
  ... % BASIC.COD.RESIDUAL(CORD, POSI, ROTI, VECI, POSJ, ROTJ, VECJ, DIST)
  constraint.basic.cod.residual(ey, posi, roti, veci, posj, rotj, vecj, 0) ; ...
  ... % 
  ... % Distance along the Z-axis to be zero
  ... % BASIC.COD.RESIDUAL(CORD, POSI, ROTI, VECI, POSJ, ROTJ, VECJ, DIST)
  constraint.basic.cod.residual(ez, posi, roti, veci, posj, rotj, vecj, 0) ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header
