function g = k2tform(k)%#codegen
%% K2TFORM Extract homogeneous transformation from kinematics state
%
% G = K2TFORM(K) extracts homogeneous transformation G from kinematics state K.
%
% Inputs:
%
%   K                       13xN or 19xN vector of kinematic states.
%
% Outputs:
%
%   G                       7xN array of homogeneous transformations.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-05
% Changelog:
%   2022-09-05
%       * Initial release



%% Parse arguments

% K2TFORM(K)
narginchk(1, 1);

% K2TFORM(___)
% G = K2TFORM(___)
nargoutchk(0, 1);



%% Algorithm

% Hyper-slice to preserve higher dimensions
g = hslice(k, 1, [1,2,3,4,5,6,7]);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
