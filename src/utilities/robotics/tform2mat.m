function m = tform2mat(g)%#codegen
%% TFORM2MAT Convert homogeneous transformation to its matrix form
%
% M = TFORM2MAT(G)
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
% Date: 2022-03-18
% Changelog:
%   2022-03-18
%       * Add deprecation notice
%   2022-03-11
%       * Initial release



%% Parse arguments

% TFORM2MAT(G)
narginchk(1, 1);

% TFORM2MAT(___)
% M = TFORM2MAT(___)
nargoutchk(0, 1);



%% Algorithm

warning('COSSEROOTS:DeprecatedFunction', 'Warning, you are using a deprecated function. Please use ''tform2tmat'' instead of ''tform2mat''.');

m = tform2tmat(g);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
