function g = tformunit(n)%#codegen
%% TFORMUNIT Create unit homogeneous transformations.
%
% G = TFORMUNIT() creates a unit homogeneous transformation.
%
% TFORMUNIT(N) creates N unit homogeneous transformations.
%
% Inputs:
%
%   N                       Scalar entry.
%
% Outputs:
%
%   G                       7xN array of homogeneous transformations.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-11
% Changelog:
%   2022-03-11
%       * Initial release



%% Parse arguments

% TFORMUNIT()
% TFORMUNIT(N)
narginchk(0, 1);

% TFORMUNIT(___)
% G = TFORMUNIT(___)
nargoutchk(0, 1);

% TFORMUNIT()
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
