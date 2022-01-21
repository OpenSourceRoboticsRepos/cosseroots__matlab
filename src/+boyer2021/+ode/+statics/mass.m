function M = mass(rod, t, y, p)
%% MASS
%
% MASS(ROD, T, Y, P)
%
% Inputs:
%
%   ROD                     Description of argument ROD
% 
%   T                       Description of argument T
% 
%   Y                       Description of argument Y
% 
%   P                       Description of argument P
%
% Outputs:
%
%   M                       Description of argument M



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-01-21
% Changelog:
%   2022-01-21
%       * Initial release



%% Parse arguments

% MASS(ROD, T, Y, P)
narginchk(4, 4);

% MASS(___)
% M = MASS(___)
nargoutchk(0, 1);



%% Algorithm

% Simple as this
M = 1e-3 * rod.Kee;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.

