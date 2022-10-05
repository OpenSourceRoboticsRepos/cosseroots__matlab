function T = axang2tform(axang)%#codegen
%% AXANG2TFORM Convert axis-angle rotation to homogeneous transformation matrix
%
% T = AXANG2TFORM(AXANG) converts axis-angle AXANG into its homogeneous
% tranformation matrix T.
%
% Inputs:
%
%   AXANG                   4xN array of axis angles where the first three
%                           elements are the axis of rotation and the last
%                           element defines the amount of rotation (in radians).
%
% Outputs:
%
%   T                       4x4xN array of homogeneous transformations.
%
% See also:
%   TFORM2AXANG



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-10-05
% Changelog:
%   2022-10-05
%     * Initial release



%% Parse arguments

% AXANG2TFORM(AXANG)
narginchk(1, 1);

% AXANG2TFORM(___)
% T = AXANG2TFORM(___)
nargoutchk(0, 1);



%% Algorithm

% Life can be so simple
T = rotm2tform(axang2rotm(axang));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
