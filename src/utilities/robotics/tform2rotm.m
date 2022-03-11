function R = tform2rotm(g)%#codegen
%% TFORM2ROTM
%
% R = TFORM2ROTM(G)
%
% Inputs:
%
%   G                       7xN array of homogeneous transformations.
%
% Outputs:
%
%   ROT                     3x3xN array of rotation matrices.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-11
% Changelog:
%   2022-03-11
%       * Initial release



%% Parse arguments

% TFORM2ROTM(G)
narginchk(1, 1);

% TFORM2ROTM(___)
% R = TFORM2ROTM(___)
nargoutchk(0, 1);



%% Algorithm

% Extract quaternion and convert to rotation matrix
R = quat2rotm(tform2quat(g));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
