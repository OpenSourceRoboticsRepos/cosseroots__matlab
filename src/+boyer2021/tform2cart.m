function [R, p] = tform2cart(g)%#codegen
%% TFORM2CART Convert homogeneous transformation into Cartesian coordinates
%
% [R, P] = TFORM2CART(G) converts homogeneous transformation G into rotation
% matrix R and translation vector P.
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
% Date: 2021-12-15
% Changelog:
%   2021-12-15
%       * Initial release



%% Parse arguments

% TFORM2CART(G)
narginchk(1, 1);

% [R, P] = TFORM2CART(___)
nargoutchk(2, 2);



%% Algorithm

R = g([1,2,3],[1,2,3],:);
p = permute(g([1,2,3],4,:), [1, 3, 2]);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.

