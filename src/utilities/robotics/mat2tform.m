function g = mat2tform(m)%#codegen
%% MAT2TFORM Turn homogeneous transformation matrix into homogeneous transformation
%
% G = MAT2TFORM(M)
%
% Inputs:
%
%   M                       4x4xN array of homogeneous transformation matrices.
%
% Outputs:
%
%   G                       7xN array of homogeneous transformations.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-11
% Changelog:
%   2022-03-11
%       * Initial release



%% Parse arguments

% MAT2TFORM(M)
narginchk(1, 1);

% MAT2TFORM(___)
% G = MAT2TFORM(___)
nargoutchk(0, 1);



%% Algorithm

% Just stack quaternions and translations
g = [ ...
  rotm2quat(g([1,2,3],[1,2,3],:)) ; ...
  permute(g([1,2,3],4,:), [1, 3, 2]) ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
