function T = tformrand(n)%#codegen
%% TFORMRAND Uniformly distributed random homogeneous transformation matrices
%
% R = TFORMRAND() creates 1 uniformly distributed random rotation matrices.
%
% R = TFORMRAND(N) creates N uniformly distributed random rotation matrices.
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

% TFORMRAND()
% TFORMRAND(N)
narginchk(0, 1);

% TFORMRAND(___)
% R = TFORMRAND(___)
nargoutchk(0, 1);

% TFORMRAND()
if nargin < 1 || isempty(n)
  n = 1;
end



%% Algorithm

T = cart2tform(rotmrand(n), trvecrand(n));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
