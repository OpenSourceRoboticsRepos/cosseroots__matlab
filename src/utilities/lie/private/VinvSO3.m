function Vinv = VinvSO3(w, stol)%#codegen
%% VINVSO3
%
% VINV = VINVSO3(W)
%
% VINV = VINVSO3(W, STOL)
%
% Inputs:
%
%   W                       3xN array of rotation vectors in so(3).
%
%   STOL                    Scalar value for singularity tolerance.
%                           Default: 1e-6
%
% Outputs:
%
%   VINV                    3x3xN array of projection matrices.
%
% References:
%   Eathen Eade 2017 - Lie Groups for 2D and 3D Transformations.
%   https://ethaneade.com/lie.pdf
%
% See also:
%   VSO3
%
% Authors:
%   Philipp Tempel <philipp.tempel@ls2n.fr>



%% Parse arguments

% VINVSO3(V)
% VINVSO3(V, STOL)
narginchk(1, 2);

% VINVSO3(___)
% VINV = VINVSO3(___)
nargoutchk(0, 1);

% VINVSO3(V)
if nargin < 2 || isempty(stol)
  stol = 1e-6;
end



%% Algorithm

% Count vectors
nw = size(w, 2);

% Caclulate a = sin(||w||) / ||w|| and b = 2 * (1 - cos(||w||)) / ||w||^2
[a, b] = abbracket(w);

% Get norm of vectors
wn = vecnorm(w, 2, 1);
wn2 = wn .^ 2;

% Pre-calc skew-symmetric matrix
wskew = vec2skew(w);

% Coefficients of the equation
c1 = -1 / 2 .* ones(3, 3, nw);
c2 = repmat(permute((1 - a ./ b) ./ wn2, [1, 3, 2]), 3, 3, 1);

% Find singular i.e., close-to-zero vector norms
indsing = isclose(wn, 0, stol);

% Handle singular values
c1(:,:,indsing) = -1 / 2;
c2(:,:,indsing) = +1 / 12;

% Calculate matrix
Vinv = repmat(eye(3, 3), 1, 1, nw) + ...
        + c1 .* wskew + ...
        + c2 .* pagemult(wskew, wskew);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
