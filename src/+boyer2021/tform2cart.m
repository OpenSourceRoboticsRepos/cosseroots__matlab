function [R, p] = tform2cart(g)%#codegen
%% TFORM2CART Convert homogeneous transformation into Cartesian coordinates
%
% [R, P] = TFORM2CART(G) converts homogeneous transformation G into rotation
% matrix R and translation vector P.
%
% [R, P] = TFORM2CART() uses the default homogeneous transformation matrix G.
%
% Inputs:
%
%   G                       4x4xN homogeneous transformation matrices.
%
% Outputs:
%
%   R                       3x3xN rotation matrices.
% 
%   P                       3xN translation vectors



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-01-21
% Changelog:
%   2022-01-21
%       * Code cleanup
%   2021-12-17
%       * Add support for no arguments returning the rotation and translation of
%       the unit homogeneous transformation matrix
%   2021-12-15
%       * Initial release



%% Parse arguments

% TFORM2CART()
% TFORM2CART(G)
narginchk(0, 1);

% [R, P] = TFORM2CART(___)
nargoutchk(2, 2);

% TFORM2CART()
if nargin < 1
  g = [ ...
    1.0 , 0.0 , 0.0 , 0.0 ; ...
    0.0 , 1.0 , 0.0 , 0.0 ; ...
    0.0 , 0.0 , 1.0 , 0.0 ; ...
    0.0 , 0.0 , 0.0 , 1.0 ; ...
  ];
end



%% Algorithm

R = g([1,2,3],[1,2,3],:);
p = permute(g([1,2,3],4,:), [1, 3, 2]);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
