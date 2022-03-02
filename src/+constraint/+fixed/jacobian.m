function [jaci, jacj] = jacobian(posi, roti, veci, posj, rotj, vecj)
%% JACOBIAN Jacobian of a fixed joint constraint.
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
%   JACI                    3x6 matrix of constraint jacobian on body I.
%
%   JACJ                    3x6 matrix of constraint jacobian on body J.
%
% See also:
%   CONSTRAINT.FIXED.RESIDUAL CONSTRAINT.BASIC.DP1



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
%       * Initial release from `constraint.fixedplanar.jacobian` and
%       `constraint.fixedspatial.jacobian`



%% Calculate jacobian

% Commonly used matrices
eyf_f = eye(3);
eym_m = eye(3);
zef_m = zeros(3, 3);

% Jacobian on left body
jaci = [ ...
    +eyf_f ...
  , +vec2skew(roti * veci) ; ...
     zef_m ...
  , +eym_m ...
];

% Jacobian on right body
jacj = [ ...
    -eyf_f...
  , -vec2skew(rotj * vecj) ; ...
     zef_m ...
  , -eym_m ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header
