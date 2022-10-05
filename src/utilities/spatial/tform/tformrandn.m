function T = tformrandn(n)%#codegen
%% TFORMRANDN Normally distributed random homogeneous transformation matrices
%
% T = TFORMRANDN() creates 1 normally distributed random homogenous
% transformation matrix.
%
% T = TFORMRANDN(N) creates N normally distributed random homogeneous
% transformation matrices.
%
% Inputs:
%
%   N                       Scalar number of how many transformation matrices to
%                           create.
%
% Outputs:
%
%   T                       4x4xN array of random homogeneous transformation
%                           matrices.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-10-05
% Changelog:
%   2022-10-05
%     * Initial release



%% Parse arguments

% TFORMRANDN()
% TFORMRANDN(N)
narginchk(0, 1);

% TFORMRANDN(___)
% R = TFORMRANDN(___)
nargoutchk(0, 1);

% TFORMRANDN()
if nargin < 1 || isempty(n)
  n = 1;
end



%% Algorithm

T = cart2tform(rotmrandn(n), trvecrandn(n));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
