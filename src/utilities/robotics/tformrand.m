function g = tformrand(n)
%% TFORMRAND
%
% G = TFORMRAND()
%
% G = TFORMRAND(N)
%
% Inputs:
%
%   N                       Number of random homogeneous transformations to
%                           create.
%                           Default: 1
%
% Outputs:
%
%   G                       7xN array of homogeneous transformations.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-07
% Changelog:
%   2022-09-07
%       * Fix error when creating N (more than one random) TFORM as there would
%       not be N quaternions
%   2022-09-04
%       * Use `TFORM` to create the transformation object rather than directly
%       concatenating it
%       * Make sure that random position values are within the range [-1 , 1]
%   2022-03-17
%       * Initial release



%% Parse arguments

% TFORMRAND()
% TFORMRAND(N)
narginchk(0, 1);

% TFORMRAND(___)
% G = TFORMRAND(___)
nargoutchk(0, 1);

% TFORMRAND()
if nargin < 1 || isempty(n)
  n = 1;
end



%% Algorithm

g = tform(quatrand(n), 2 * ( rand(3, n) - 0.5));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
