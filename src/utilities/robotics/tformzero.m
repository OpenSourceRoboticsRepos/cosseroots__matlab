function g = tformzero(n)%#codegen
%% TFORMZERO Create zero homogeneous transformations.
%
% A zero homogeneous transformation is assumed to represent a voiding rotation
% and voiding translation i.e., R = eye(3, 3), and p = zeros(3, 1).
%
% G = TFORMZERO() creates a zero homogeneous transformation.
%
% TFORMZERO(N) creates N zero homogeneous transformations.
%
% Inputs:
%
%   N                       Scalar entry.
%
% Outputs:
%
%   G                       7xN array of "zero" homogeneous transformations.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-11
% Changelog:
%   2022-03-11
%       * Initial release



%% Parse arguments

% TFORMZERO()
% TFORMZERO(N)
narginchk(0, 1);

% TFORMZERO(___)
% G = TFORMZERO(___)
nargoutchk(0, 1);

% TFORMZERO()
if nargin < 1 || isempty(n)
  n = 1;
end



%% Algorithm

% Dispatch
g = tform(repmat(quatunit(), 1, n), zeros(3, n));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
