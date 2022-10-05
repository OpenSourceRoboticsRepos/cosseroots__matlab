function [R, p] = tpar2cart(g)%#codegen
%% TPAR2CART
%
% [R, P] = TPAR2CART(G)
%
% Inputs:
%
%   G                       7xN array of homogeneous transformations parameters.
%
% Outputs:
%
%   R                       3x3xN array of rotation matrices.
%
%   P                       3xN array of translation vectors.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-10-05
% Changelog:
%   2022-10-05
%       * Rename to `TPAR2CART` to not collide with the Robotics Toolbox'
%       internal implementations of homogeneous transformation matrices
%   2022-08-12
%       * Initial release



%% Parse arguments

% TPAR2CART(G)
narginchk(1, 1);

% [R, P] = TPAR2CART(___)
nargoutchk(2, 2);



%% Algorithm

% Dispatch
R = tpar2rotm(g);
p = tpar2trans(g);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
