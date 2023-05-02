function g = tparrand(varargin)%#codegen
%% TPARRAND Uniformly distributed random homogeneous transformation parameters
%
% G = TPARRAND() creates 1 uniformly distributed random homogeneous
% transformation parameter.
%
% G = TPARRAND(N) creates N uniformly distributed random homogeneous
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
%     * Make sure argument N is used as full integer
%     * Rename to `TPARRAND` to not collide with the Robotics Toolbox'
%     internal implementations of homogeneous transformation matrices
%   2022-09-07
%     * Fix error when creating N (more than one random) TFORM as there would
%     not be N quaternions
%   2022-09-04
%     * Use `TFORM` to create the transformation object rather than directly
%     concatenating it
%     * Make sure that random position values are within the range [-1 , 1]
%   2022-03-17
%     * Initial release



%% Parse arguments

% TPARRAND()
% TPARRAND(N)
% TPARRAND(S)
% TPARRAND(S, N)
narginchk(0, 2);

% TPARRAND(___)
% G = TPARRAND(___)
nargoutchk(0, 1);

% Retrieve a possibly passed `RANDSTREAM` object
[s, args, nargs] = objectcheck('RandStream', varargin{:});

% TPARRAND()
% TPARRAND(N)
if isempty(s)
  s = RandStream.getGlobalStream();
end

% Default arguments
n = 1;

% TPARRAND(N)
if nargs > 0 && ~isempty(args{1})
  n = args{1};
  args(1) = [];
end



%% Algorithm

g = tpar(quatrand(s, n, args{:}), trvecrand(s, n, args{:}));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
