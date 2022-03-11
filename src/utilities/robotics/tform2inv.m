function gi = tform2inv(g)%#codegen
%% TFORM2INV Calculate inverse of homogeneous transformation matrix
%
% GI = TFORM2INV(G)
%
% Inputs:
%
%   G                       7xN array of homogeneous transformations.
%
% Outputs:
%
%   GI                      7xN array of inverse homogeneous transformation
%                           matrices.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-11
% Changelog:
%   2022-03-11
%       * Initial release



%% Parse arguments

% TFORM2INV(G)
narginchk(1, 1);

% TFORM2INV(___)
% GI = TFORM2INV(___)
nargoutchk(0, 1);



%% Algorithm

% Ensure T is a column vector
g = reshape(g, 7, []);

% Count number of transformations
nn = size(g, 2);

% Get quaternions, rotations, and positions
q = tform2quat(g);
R = tform2rotm(g);
p = tform2trans(g);

% Build vector
gi = zeros(7, nn);
% Inverse of rotation is R^t which is equal to q^(-1), the inverse quaternion
gi([1,2,3,4],:) = quatinv(q);
% Inverse of translation is -R^t * p
gi([5,6,7],:) = permute(pagemult(permute(-R, [2, 1, 3]), permute(p, [1, 3, 2])), [1, 3, 2]);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
