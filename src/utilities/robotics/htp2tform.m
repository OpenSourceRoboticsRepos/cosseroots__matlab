function t = htp2tform(h)%#codegen
%% HTP2TFORM Convert homogeneous transformation parameters into its transformation form
%
% T = HTP2TFORM(H) converts homogeneous transformation matrix parameters H into
% transformation matrix T.
%
% Inputs:
%
%   H                       7xN array of homogeneous transformation parameters
%                           composed of [ Q , P ], quaternions Q and translation
%                           P.
%
% Outputs:
%
%   T                       4x4xN array of homogeneous transformation matrices.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-16
% Changelog
%   2022-02-16
%       * Fix error when prodiving N homogeneous transformation parameters.
%   2022-02-14
%       * Initial release



%% Parse arguments

% HTP2TFORM(H)
narginchk(1, 1);

% HTP2TFORM(___)
% T = HTP2TFORM(___)
nargoutchk(0, 1);



%% Algorithm

% Number of transformations
nh = size(h, 2);

% Get rotation and position
R = htp2rotm(h);
p = permute(htp2trans(h), [1, 3, 2]);

% And concatenate
t = cat(1, cat(2, R, p), cat(2, zeros(1, 3, nh), ones(1, 1, nh)));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
