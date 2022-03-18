function g = tmat2tform(m)
%% TMAT2TFORM Convert a transformation matrix to its homogeneous transformation
%
% G = TMAT2TFORM(M)
%
% Inputs:
%
%   M                       6x6xN array of transformation matrices.
%
% Outputs:
%
%   G                       7xN array of homogeneous transformations.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-18
% Changelog:
%   2022-03-18
%       * Initial release



%% Parse arguments

% TMAT2TFORM(M)
narginchk(1, 1);

% TMAT2TFORM(___)
% G = TMAT2TFORM(___)
nargoutchk(0, 1);



%% Algorithm

g = tform( ...
  ... % Extract rotation matrix and convert to quaternions
    rotm2quat(m([1,2,3],[1,2,3],:)) ...
  ... % Extract positions and move pages into second dimension
  , permute(m([1,2,3],4,:), [1, 3, 2]) ...
);



end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
