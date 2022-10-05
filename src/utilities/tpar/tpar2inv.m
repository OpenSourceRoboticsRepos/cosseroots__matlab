function gi = tpar2inv(g)%#codegen
%% TPAR2INV Calculate inverse of homogeneous transformation matrix
%
% GI = TPAR2INV(G)
%
% Inputs:
%
%   G                       7xN array of homogeneous transformations parameters.
%
% Outputs:
%
%   GI                      7xN array of inverse homogeneous transformation
%                           matrices.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-10-05
% Changelog:
%   2022-10-05
%       * Rename to `TPAR2INV` to not collide with the Robotics Toolbox'
%       internal implementations of homogeneous transformation matrices
%   2022-03-11
%       * Initial release



%% Parse arguments

% TPAR2INV(G)
narginchk(1, 1);

% TPAR2INV(___)
% GI = TPAR2INV(___)
nargoutchk(0, 1);



%% Algorithm

% Ensure T is a column vector
g = reshape(g, 7, []);

% Count number of transformations
nn = size(g, 2);

% Get quaternions, rotations, and positions
q = tpar2quat(g);
R = tpar2rotm(g);
p = tpar2trans(g);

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
