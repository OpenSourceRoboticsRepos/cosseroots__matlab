function v = logSE3(R, p, stol)%#codegen
%% LOGSE3
%
% Inputs:
%
%   R                       3x3xN array of rotation matrices.
%
%   P                       3xN array of positions.
%
%   STOL                    Scalar value of singularity tolerance used in
%                           calculating singular rotations.
%
% Outputs:
%
%   V                       6xN array of logarithms of (R,p) on SE3
%
% See also:
%   EXPSE3 LOGSO3 EXPSO3



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-04-07
% Changelog:
%   2022-04-07
%     * Add codegen directive
%   2022-02-16
%       * Initial release



%% Parse arguments

% LOGSE3(R, P)
% LOGSE3(R, P, STOL)
narginchk(2, 3);

% LOGSE3(___)
% V = LOGSE3(___)
nargoutchk(0, 1);

% LOGSE3(R, P)
if nargin < 3
  stol = [];
end



%% Algorithm

% Count samples
nr = size(R, 3);

% Push columns into pages
p = permute(p, [1, 3, 2]);

% Logarithm of rotation matrix
w = logSO3(R, stol);
wn_ = sqrt(sum(w .^ 2, 1));
singind = isclose(wn_, 0, stol);
wn = repmat(permute(wn_, [1, 3, 2]), [3, 3, 1]);

% Pre-calculated matrices
wskew = vec2skew(w);
E = repmat(eye(3, 3), 1, 1, nr);

% Mapping of A
A = E + ...
    + ( E - cos(wn) ) ./ ( wn .^ 2 ) .* wskew + ...
    + ( wn - sin(wn) ) ./ ( wn .^ 3 ) .* pagemult(wskew, wskew);
% Singular rotation vectors mean unit rotation matrix
A(:,:,singind) = E(:,:,singind);
% Mapping of A^{-1}
Ainv = pageinv(A);
% Calculate A^{-1} * p
Aip = permute(pagemult(Ainv, p), [1, 3, 2]);

% Concatenate vectors
v = cat( ...
    1 ...
  , w ...
  , Aip ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
