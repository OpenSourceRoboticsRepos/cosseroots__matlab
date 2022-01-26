function g = cart2tform(R, p)%#codegen
%% CART2TFORM Calculate the homogeneous transformation matrix for R and P
%
% G = CART2TFORM(R, P) calculates the homogeneous transformation matrix G given
% rotation matrix R and translation vector P.
%
% Inputs:
%
%   R                       3x3xN rotation matrices
% 
%   P                       3xN translation vectors
%
% Outputs:
%
%   G                       4x4xN homogeneous transformation matrices



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-01-21
% Changelog:
%   2022-01-21
%       * Code cleanup
%   2021-12-17
%       * Add support for no arguments returning the unit homogeneous
%       transformation matrix
%   2021-12-15
%       * Initial release



%% Parse arguments

% CART2TFORM()
% CART2TFORM(R)
% CART2TFORM(R, P)
narginchk(0, 2);

% G = CART2TFORM(___)
nargoutchk(0, 1);

% CART2TFORM()
if nargin < 1 || isempty(R)
  R = [ ...
    1.0 , 0.0 , 0.0 ; ...
    0.0 , 1.0 , 0.0 ; ...
    0.0 , 0.0 , 1.0 ; ...
  ];

end

% CART2TFORM(R)
if nargin < 2 || isempty(p)
  p = [ 0.0 ; 0.0 ; 0.0 ];
end

% Count number of variables
n = size(R, 3);



%% Algorithm

% Initialize array
g = zeros(4, 4, n, 'like', R);
% Rotation
g([1,2,3],[1,2,3],:) = R;
% Translation
g([1,2,3],4,:) = permute(p, [1, 3, 2]);
% One in bottom-right corner
g(4,4,:) = ones(1,1,n);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
