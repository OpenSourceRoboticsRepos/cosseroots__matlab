function h = tform2htp(t)
%% TFORM2HTP Convert homogeneous transformation matrix into its parameter form
%
% H = TFORM2HTP(T)
%
% Inputs:
%
%   T                       4x4xN array of homogeneous transformation matrices.
%
% Outputs:
%
%   H                       7xN array of homogeneous transformation parameters.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-16
% Changelog:
%   2022-02-16
%       * Initial release



%% Parse arguments

% TFORM2HTP(T)
narginchk(1, 1);

% H = TFORM2HTP(___)
nargoutchk(0, 1);



%% Algorithm

h = [ ...
  rotm2quat(t([1,2,3],[1,2,3],:)) ; ...
  permute(t([1,2,3],4,:), [1, 3,2 ]) ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
