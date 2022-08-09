function w = twistunit(n)%#codegen
%% TWISTUNIT Create a unit twist i.e., a twist of all ones
%
% W = TWISTUNIT() creates a 6D unit twist i.e., a 6x1 vector of all ones.
%
% W = TWISTUNITS(N) creates a N 6x1 unit twist vectors i.e., a 6xN unit twist
% array.
%
% Inputs:
% 
%   N                       Number of twists to create.
%
% Outputs:
%
%   W                       6xN array of unit twists.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-09
% Changelog:
%   2022-08-09
%       * Update H1
%       * Change definition of "unit twist" now following the math definition
%       i.e., a unit twist is a twist of all ones
%   2022-04-26
%       * Initial release



%% Parse arguments

% TWISTUNIT()
% TWISTUNIT(N)
narginchk(0, 1);

% TWISTUNIT(___)
% W = TWISTUNIT(___)
nargoutchk(0, 1);

% TWISTUNIT()
if nargin < 1 || isempty(n)
  n = 1;
end



%% Algorithm

warning('You used `TWISTUNIT`. Are you sure you did not intent do use `TWISTZERO`?');

w = ones(6, n);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
