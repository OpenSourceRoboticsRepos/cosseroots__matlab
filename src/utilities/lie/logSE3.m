function y = logSE3(T, stol)%#codegen
%% LOGSE3
%
% LOGSE3(T)
%
% LOGSE3(T, STOL)
%
% Inputs:
%
%   T                       4x4xN array of homogeneous transformation matrices.
%
%   STOL                    Scalar value for singularity tolerance.
%                           Default: 1e-6
%
% Outputs:
%
%   M                       6xN array of logarithm on SE(3) associated with R
%                           and P.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2023-01-30
% Changelog:
%   2023-01-30
%     * Change function declaration to expect homogeneous transformation matrix
%     T instead of R and P separately
%   2022-04-07
%     * Add codegen directive
%   2022-02-16
%     * Initial release



%% Parse arguments

% LOGSE3(T)
% LOGSE3(T, STOL)
narginchk(1, 2);

% LOGSE3(___)
% V = LOGSE3(___)
nargoutchk(0, 1);

% LOGSE3(T)
if nargin < 2 || isempty(stol)
  stol = [];
end



%% Algorithm

% Count number of vectors
nv = size(T, 3);

% Split transformation matrices into their rotation and translation parts
[R, p] = tform2cart(T);

% Pre-calculate logarithm of rotation matrix
t = logSO3(R, stol);

% Build output
y = zeros(6, nv);
y(1:3,:) = t;
y(4:6,:) = permute(pagemult(permute(tSO3(t), [2, 1, 3]), permute(p, [1, 3, 2])), [1, 3, 2]);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
