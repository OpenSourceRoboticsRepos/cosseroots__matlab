function p = trvecrand(n)%#codegen
%% TRVECRAND Uniformly distributed random translation vectors
%
% P = TRVECRAND() creates 1 uniformly distributed random translation vector in
% the range [ -1 , +1 ].
%
% P = TRVECRAND(N) creates N uniformly distributed random translation vectors.
%
% Inputs:
%
%   N                       Scalar number of how many translation vectors to
%                           create.
%
% Outputs:
%
%   R                       3xN array of random translation vectors.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-10-05
% Changelog:
%   2022-10-05
%     * Initial release



%% Parse arguments

% TRVECRAND()
% TRVECRAND(N)
narginchk(0, 1);

% TRVECRAND(___)
% P = TRVECRAND(___)
nargoutchk(0, 1);

% TRVECRAND()
if nargin < 1 || isempty(n)
  n = 1;
end



%% Algorithm

p = 2 * ( rand(3, n) - 0.5 );


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
