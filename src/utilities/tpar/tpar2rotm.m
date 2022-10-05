function R = tpar2rotm(g)%#codegen
%% TPAR2ROTM
%
% R = TPAR2ROTM(G)
%
% Inputs:
%
%   G                       7xN array of homogeneous transformations parameters.
%
% Outputs:
%
%   ROT                     3x3xN array of rotation matrices.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-10-05
% Changelog:
%   2022-10-05
%       * Rename to `TPAR2ROTM` to not collide with the Robotics Toolbox'
%       internal implementations of homogeneous transformation matrices
%   2022-03-11
%       * Initial release



%% Parse arguments

% TPAR2ROTM(G)
narginchk(1, 1);

% TPAR2ROTM(___)
% R = TPAR2ROTM(___)
nargoutchk(0, 1);



%% Algorithm

% Extract quaternion and convert to rotation matrix
R = quat2rotm(tpar2quat(g));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
