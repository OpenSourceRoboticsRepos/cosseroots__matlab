function g = trans2tpar(p)%#codegen
%% TRANS2TPAR
%
% G = TRANS2TPAR(P)
%
% Inputs:
%
%   P                       3xN array of translation vectors.
%
% Outputs:
%
%   G                       7xN array of homogeneous transformations parameters.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-10-05
% Changelog:
%   2022-10-05
%       * Rename to `TRANS2TPAR` to not collide with the Robotics Toolbox'
%       internal implementations of homogeneous transformation matrices
%   2022-03-11
%       * Initial release



%% Parse arguments

% TRANS2TPAR(P)
narginchk(1, 1);

% TRANS2TPAR(___)
% G = TRANS2TPAR(___)
nargoutchk(0, 1);



%% Algorithm

% Ensure P is a column vector
p = reshape(p, 3, []);

% Create the transformations
g = tpar(quatzeros(size(p, 2)), p);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
