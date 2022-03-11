function g = rotm2tform(R)%#codegen
%% ROTM2TFORM
%
% G = ROTM2TFORM(R)
%
% Inputs:
%
%   R                       3x3xN array of rotation matrices.
%
% Outputs:
%
%   G                       7xN array of homogeneous transformations.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-11
% Changelog:
%   2022-03-11
%       * Initial release



%% Parse arguments

% ROTM2TFORM(R)
narginchk(1, 1);

% ROTM2TFORM(___)
% G = ROTM2TFORM(___)
nargoutchk(0, 1);



%% Algorithm

% Dispatch
g = quat2tform(rotm2quat(R));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
