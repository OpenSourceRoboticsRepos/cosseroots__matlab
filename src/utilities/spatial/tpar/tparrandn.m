function g = tparrandn(n)%#codegen
%% TPARRAND Normally distributed random homogeneous transformation parameters
%
% G = TPARRANDN() creates 1 normally distributed random homogeneous
% transformation parameter.
%
% G = TPARRANDN(N) creates N normally distributed random homogeneous
% transformation parameters.
%
% Inputs:
%
%   N                       Number of random homogeneous transformations to
%                           create.
%                           Default: 1
%
% Outputs:
%
%   G                       7xN array of homogeneous transformations parameters.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-10-05
% Changelog:
%   2022-10-05
%     * Initial release



%% Parse arguments

% TPARRANDN()
% TPARRANDN(N)
narginchk(0, 1);

% TPARRANDN(___)
% G = TPARRANDN(___)
nargoutchk(0, 1);

% TPARRANDN()
if nargin < 1 || isempty(n)
  n = 1;
end



%% Algorithm

n = fix(abs(n));

g = tpar(quatrandn(n), 2 * ( randn(3, n) - 0.5));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
