function r = residual(posi, roti, veci, posj, rotj, vecj)%#codegen
%% RESIDUAL Constraint residual of a free joint
%
% RESIDUAL(POSI, ROTI, VECI, POSJ, ROTJ, VECJ) calculates the constraint
% residual of a free joint. A free joint has no residual so it returns an empty
% zeros array.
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
%   R                       0x1 vector of constraint residual of a free joint.
%
% See also:
%   CONSTRAINT.FREE.JACOBIAN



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
%       * Initial release from `constraint.freeplanar.residual` and
%       `constraint.freespatial.residual`



%% Parse arguments

% RESIDUAL(POSI, ROTI, VECI, POSJ, ROTJ, VECJ)
narginchk(6, 6);
% RESIDUAL(...)
% R = RESIDUAL(...)
nargoutchk(0, 1);



%% Algorithm

% No constraint residual
r = zeros(0, 1);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header
