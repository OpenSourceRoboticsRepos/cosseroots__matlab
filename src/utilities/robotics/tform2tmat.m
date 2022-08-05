function m = tform2tmat(g)%#codegen
%% TFORM2TMAT Convert homogeneous transformation to its matrix form
%
% M = TFORM2TMAT(G)
%
% Inputs:
%
%   G                       7xN array of homogeneous transformations.
%
% Outputs:
%
%   M                       4x4xN array of homogeneous transformation matrices.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-05
% Changelog:
%   2022-08-05
%       * Code formatting
%   2022-03-11
%       * Initial release



%% Parse arguments

% TFORM2TMAT(G)
narginchk(1, 1);

% TFORM2TMAT(___)
% M = TFORM2TMAT(___)
nargoutchk(0, 1);



%% Algorithm

% Ensure T is a column vector
g = reshape(g, 7, []);

% Count number of transformations
nn = size(g, 2);

% Get rotation matrix and positions
R = tform2rotm(g);
p = tform2trans(g);

% Build matrix
m = zeros(4, 4, nn);
m(4,4,:)             = ones(1, 1, nn);
m([1,2,3],[1,2,3],:) = R;
m([1,2,3],4,:)       = permute(p, [1, 3, 2]);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
