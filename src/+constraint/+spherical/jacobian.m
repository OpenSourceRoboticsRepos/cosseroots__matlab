function [jaci, jacj] = jacobian(posi, roti, veci, posj, rotj, vecj)
%% JACOBIAN Jacobian of a spherical joint constraint.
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
%   JACI                    3x6 matrix of constraint jacobian on body I.
%
%   JACJ                    3x6 matrix of constraint jacobian on body J.
%
% See also:
%   CONSTRAINT.SPHERICAL.RESIDUAL CONSTRAINT.BASIC.COD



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
%       * Fix call to now-packaged `cod` jacobian
%       * Fix H1 documentation
%   2020-12-03
%       * Initial release



%% Parse arguments

% JACOBIAN(POSI, ROTI, VECI, POSJ, ROTJ, VECJ)
% JACOBIAN(RI, AI, SI, RJ, AJ, SJ)
narginchk(6, 6);
% [JACI, JACJ] = JACOBIAN(POSI, ROTI, VECI, POSJ, ROTJ, VECJ)
nargoutchk(2, 2);



%% Algorithm

persistent ex ey ez
if isempty(ex)
  ex = [1.0; 0.0; 0.0];
  ey = [0.0; 1.0; 0.0];
  ez = [0.0; 0.0; 1.0];
  
end

% Ensure X-coordinate coincides
% COD.JACOBIAN(CORD, POSI, ROTI, VECI, POSJ, ROTJ, VECJ, DIST)
[jaci_x, jacj_x] = constraint.basic.cod.jacobian(ex, posi, roti, veci, posj, rotj, vecj, 0);

% Ensure Y-coordinate coincides
% COD.JACOBIAN(CORD, POSI, ROTI, VECI, POSJ, ROTJ, VECJ, DIST)
[jaci_y, jacj_y] = constraint.basic.cod.jacobian(ey, posi, roti, veci, posj, rotj, vecj, 0);

% Ensure Z-coordinate coincides
% COD.JACOBIAN(CORD, POSI, ROTI, VECI, POSJ, ROTJ, VECJ, DIST)
[jaci_z, jacj_z] = constraint.basic.cod.jacobian(ez, posi, roti, veci, posj, rotj, vecj, 0);

% Build jacobian on body I
jaci = [ jaci_x ; jaci_y ; jaci_z ];

% Build jacobian on body J
jacj = [ jacj_x ; jacj_y ; jacj_z ];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header
