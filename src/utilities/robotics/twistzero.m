function w = twistzero(n)%#codegen
%% TWISTZERO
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

% TWISTZERO()
% TWISTZERO(N)
narginchk(0, 1);

% TWISTZERO(___)
% W = TWISTZERO(___)
nargoutchk(0, 1);

% TWISTZERO()
if nargin < 1 || isempty(n)
  n = 1;
end



%% Algorithm

w = zeros(6, n);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
