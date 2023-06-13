function R = VSO3(v, stol)%#codegen
%% VSO3
%
% R = VSO3(V)
%
% R = VSO3(V, STOL)
%
% Inputs:
%
%   V                       3xN array of rotation vectors.
%
%   STOL                    Scalar value for singularity tolerance.
%                           Default: 1e-6
%
% Outputs:
%
%   R                       3x3xN array of rotation matrices.
%
% References:
%   Eathen Eade 2017 - Lie Groups for 2D and 3D Transformations.
%   https://ethaneade.com/lie.pdf
%
% See also:
%   VINVSO3



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-18
% Changelog:
%   2022-02-18
%     * Fix capitalization of function name in source code
%   2022-02-17
%     * Perform singularity check with `ISCLOSE(___, 0)` rather than
%     `ISSINGULAR` as the latter excludes 0 from being checked
%   2022-02-16
%     * Initial release



%% Parse arguments

% VSO3(V)
% VSO3(V, STOL)
narginchk(1, 2);

% VSO3(___)
% A = VSO3(___)
nargoutchk(0, 1);

% VSO3(V)
if nargin < 2 || isempty(stol)
  stol = 1e-6;
end



%% Algorithm

% Count vectors
nv = size(v, 2);

[a, b] = abbracket(v);

% Get norm of vectors
vn = vecnorm(v, 2, 1);
vn2 = vn .^ 2;

% Coefficients on pages
c1 = permute(b / 2, [1, 3, 2]);
c2 = permute(( 1 - a ) ./ vn2, [1, 3, 2]);

% Find singular i.e., close-to-zero vector norms
indsing = isclose(vn, 0, stol);

% Handle singular values
c1(:,:,indsing) = -1 / 2;
c2(:,:,indsing) = +1 / 6;

% Pre-calculate skew-symmetric matrix of vector
vskew = vec2skew(v);

% Matrix 
R = repmat(eye(3, 3), 1, 1, nv) + ...
    + c1 .* vskew + ...
    + c2 .* pagemult(vskew, vskew);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
