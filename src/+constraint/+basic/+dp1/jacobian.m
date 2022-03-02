function [jaci, jacj] = jacobian(roti, veci, rotj, vecj, dotp)%#codegen
%% JACOBIAN Dot product of two vectors on two bodies
%
% [JACI, JACJ] = JACOBIAN(ROTI, VECI, ROTJ, VECJ) calculates the residual of
% perpendicularity of vectors VECI and VECJ.
%
% [JACI, JACJ] = JACOBIAN(ROTI, VECI, ROTJ, VECJ, DOTP) enforces the dot product
% between VECI and VECJ to be DOTP.
%
% Inputs:
%
%   ROTI                    3x3 orientation of body I.
%
%   VECI                    3x1 vector on body I.
%
%   ROTJ                    3x3 orientation of body J.
%
%   VECJ                    3x1 vector on body J.
%
%   DOTP                    Scalar value of the dot product between the vector
%                           VECI and vector VECJ.
%                           Default: 0 (i.e., perpendicularity).
%
% Outputs:
%
%   JACI                    1x6 vector of the dot-product type-1 constraint
%                           Jacobian on body I.
%
%   JACJ                    1x6 vector of the dot-product type-1 constraint
%                           Jacobian on body J.
%
% See also
%   CONSTRAINT.BASIC.DP1.RESIDUAL



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-02
% Changelog:
%   2022-03-02
%       * Update H1 documentation format
%   2021-12-14
%       * Remove generalization for planar and spatial case and only support
%       spatial/3D case
%   2021-03-01
%       * Generalize for planar/2D and spatial/3D case
%   2020-12-18
%       * Initial release



%% Parse arguments

% JACOBIAN(ROTI, VECI, ROTB, VECJ)
% JACOBIAN(ROTI, VECI, ROTB, VECJ, DOTP)
narginchk(4, 5);
% [JACI, JACJ] = JACOBIAN(...)
nargoutchk(2, 2);

% Constraint value of reference defaults to 0
if nargin < 5 || isempty(dotp)
  dotp = 0;
  
end



%% Algorithm

% Residual given as
% r = dot(roti * veci, rotj * vecj) - dotp;

veci0 = roti * veci;
vecj0 = rotj * vecj;

ze = zeros(1, 3);

jaci = [ ...
    +ze ...
  , +transpose(vecj0) * vec2skew(veci0) ...
];

jacj = [ ...
    +ze ...
  , +transpose(veci0) * vec2skew(vecj0) ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header
