function [R, p] = tform2cart(g)%#codegen
%% TFORM2CART
%
% [R, P] = TFORM2CART(G)
%
% Inputs:
%
%   G                       7xN array of homogeneous transformations.
%
% Outputs:
%
%   R                       3x3xN array of rotation matrices.
%
%   P                       3xN array of translation vectors.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-12
% Changelog:
%   2022-08-12
%       * Initial release



%% Parse arguments

% TFORM2CART(G)
narginchk(1, 1);

% [R, P] = TFORM2CART(___)
nargoutchk(2, 2);



%% Algorithm

% Dispatch
R = tform2rotm(g);
p = tform2trans(g);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
