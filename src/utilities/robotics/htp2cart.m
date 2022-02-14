function [R, p] = htp2cart(h)%#codegen
%% HTP2CART Convert homogeneous transformation parameters into Cartesian coordinates
%
% [R, P] = HTP2CART(H)
%
% Inputs:
%
%   H                       7xN array of homogeneous transformation parameters.
%
% Outputs:
%
%   R                       3x3xN array of rotation matrices.
% 
%   P                       3xN array of translation vectors.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-14
% Changelog:
%   2022-02-14
%       * Initial release



%% Parse arguments

% HTP2CART(H)
narginchk(1, 1);

% [R, P] = HTP2CART(___)
nargoutchk(2, 2);


%% Algorithm

% Just dispatch
R = htp2rotm(h);
p = htp2trans(h);



end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
