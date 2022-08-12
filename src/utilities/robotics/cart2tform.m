function g = cart2tform(R, p)%#codegen
%% CART2TFORM Convert Cartesian coordinates to homogeneous transformations
%
% G = CART2FORM(R, P) converts rotation R and positions P into homogeneous
% transformation G.
%
% Inputs:
%
%   R                       3x3N array of rotation matrices.
%
%   P                       3xN array of linear positions.
%
% Outputs:
%
%   G                       7xN array of homogeneous transformations.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-12
% Changelog:
%   2022-08-12
%       * Initial release



%% Parse arguments

% CART2TFORM(R, P)
narginchk(2, 2);

% CART2TFORM(__)
% G = CART2TFORM(__)
nargoutchk(0, 1);



%% Algorithm

% Convert and create
g = tform(rotm2quat(R), p);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
