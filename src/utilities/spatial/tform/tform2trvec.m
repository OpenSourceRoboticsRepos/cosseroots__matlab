function tr = tform2trvec(T)%#codegen
%% TFORM2TRVEC Convert homogeneous transformation to translation vector
%
% TR = TFORM2TRVEC(T) converts homogenous transformation T to translation vector
% TR.
%
% Inputs:
%
%   T                       4x4xN array of homogeneous transformations.
%
% Outputs:
%
% See also:
%   TRVEC2TFORM



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-10-05
% Changelog:
%   2022-10-05
%     * Initial release



%% Parse arguments

% TFORM2TRVEC(T)
narginchk(1, 1);

% TFORM2TRVEC(___)
% TR = TFORM2TRVEC(___)
nargoutchk(0, 1);



%% Algorithm

% Extract and normalize by last element (which is a scaling factor)
tr = permute(T(1:3,4,:) ./ repmat(T(4,4,:), [3, 1, 1]), [1, 3, 2]);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
