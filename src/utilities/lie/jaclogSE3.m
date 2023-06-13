function jy = jaclogSE3(T, stol)
%% JACLOGSE3 Jacobian of LOGSO3
%
% JY = JACLOGSE3(T) calculates the Jacobian of the logarithmic map from SE(3) to
% SO(3).
%
% Inputs:
%
%   T                       4x4xN array of homogeneous transformation matrices.
% 
%   STOL                    Scalar tolerance at which to consider LOGSE3(R(T))
%                           to be the identity rotation.
%
% Outputs:
%
%   JY                      6x6xN array of Jacobian of logarithmic map on SE(3).
%
% See also:
%   JACLOGSO3



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>



%% Parse arguments

% JACLOGSE3(T)
% JACLOGSE3(T, STOL)
narginchk(1, 2);

% JACLOGSE3(___)
% JY = JACLOGSE3(___)
nargoutchk(0, 1);

% JACLOGSE3(T)
if nargin < 1 || isempty(stol)
  stol = [];
end



%% Algorithm

% Count number of poses
nt = size(T, 3);

% Extract rotation matrix
R = tform2rotm(T);

% And build Jacobian of logSE3(T)
jy = zeros(6, 6, nt);
jy(1:3,1:3,:) = pageinv(jaclogSO3(R));
jy(4:6,4:6,:) = R;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
