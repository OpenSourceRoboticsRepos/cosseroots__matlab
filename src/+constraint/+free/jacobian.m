function [jaci, jacj] = jacobian(posi, roti, veci, posj, rotj, vecj)%#codegen
%% JACOBIAN Jacobian of a free joint constraint.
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
%   JACI                    0x6 matrix of constraint jacobian on body I.
%
%   JACJ                    0x6 matrix of constraint jacobian on body J.
%
% See also:
%   CONSTRAINT.FREE.RESIDUAL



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
%       * Initial release from `constraint.freeplanar.jacobian` and
%       `constraint.freespatial.jacobian`



%% Calculate jacobian

% Jacobian on left body
jaci = zeros(0, 6);

% Jacobian on right body
jacj = zeros(0, 6);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header
