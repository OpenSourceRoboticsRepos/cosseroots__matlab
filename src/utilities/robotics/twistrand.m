function w = twistrand(n)%#codegen
%% TWISTRAND
%
% Inputs:
% 
%   N                       Description of argument N
%
% Outputs:
%
%   W                       Description of argument W



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-04-26
% Changelog:
%   2022-04-26
%       * Initial release



%% Parse arguments

% TWISTRAND()
% TWISTRAND(N)
narginchk(0, 1);

% TWISTRAND(___)
% W = TWISTRAND(___)
nargoutchk(0, 1);

% TWISTRAND()
if nargin < 1 || isempty(n)
  n = 1;
end



%% Algorithm

w = 2 * ( rand(6, n) - 0.5 );


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
