function R = htp2rotm(h)%#codegen
%% HTP2ROTM Extract translation from homogeneous transformation parameters
%
% R = HTP2ROTM(H) extracts rotation matrix R from homogeneous transformation
% matrix parameters H.
%
% Inputs:
%
%   H                       7xN array of homogeneous transformation matrices
%                           parameters composed of [ Q , P ], quaternions Q and
%                           translation P.
%
% Outputs:
%
%   R                       3x3xN matrix of rotation matrices.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-14
% Changelog:
%   2022-02-14
%       * Initial release



%% Parse arguments

% HTP2ROTM(H)
narginchk(1, 1);

% HTP2ROTM(___)
% R = HTP2ROTM(___)
nargoutchk(0, 1);



%% Algorithm

% Extract quaternions from homogeneous transformation matrix parametrization,
% then convert into rotation matrices
R = quat2rotm(htp2quat(h));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
