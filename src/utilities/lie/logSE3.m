function y = logSE3(R, p, stol)%#codegen
%% LOGSE3
%
% LOGSE3(R, P)
%
% LOGSE3(R, P, STOL)
%
% Inputs:
%
%   R                       3x3xN array of rotation matrices.
%
%   P                       3xN array of displacement vectors.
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
% Date: 2022-04-07
% Changelog:
%   2022-04-07
%     * Add codegen directive
%   2022-02-16
%     * Initial release



%% Parse arguments

% LOGSE3(R, P)
% LOGSE3(R, P, STOL)
narginchk(2, 3);

% LOGSE3(___)
% V = LOGSE3(___)
nargoutchk(0, 1);

% LOGSE3(R, P)
if nargin < 3
  stol = [];
end



%% Algorithm

% Count number of vectors
nv = size(R, 3);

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
