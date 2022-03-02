function r = residual(roti, veci, rotj, vecj, dotp)%#codegen
%% RESIDUAL Dot product of two vectors on two bodies
%
% RESIDUAL(ROTI, VECI, ROTJ, VECJ) calculates the residual of perpendicularity
% of vectors VECI and VECJ.
%
% RESIDUAL(ROTI, VECI, ROTJ, VECJ, DOTP) enforces the dot product between VECI
% and VECJ to be DOTP.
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
%   R                       1x1 scalar constraint residual i.e., deviation of
%                           dot product of VECI and VECJ with respect to DOTP.
%
% See also
%   DOT CONSTRAINT.BASIC.DP1.JACOBIAN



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

% RESIDUAL(ROTI, VECI, ROTJ, VECJ)
% RESIDUAL(ROTI, VECI, ROTJ, VECJ, DOTP)
narginchk(4, 5);
% RESIDUAL(...)
% R = RESIDUAL(...)
nargoutchk(0, 1);

% Constraint value of reference defaults to 0
if nargin < 5 || isempty(dotp)
  dotp = 0;
  
end



%% Algorithm

r = dot(roti * veci, rotj * vecj) - dotp;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header
