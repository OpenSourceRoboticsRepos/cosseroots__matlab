function a = state2acc(x)%#codegen
%% STATE2ACC
%
% Inputs:
%
%   X                       Description of argument X
%
% Outputs:
%
%   P                       Description of argument P



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-08
% Changelog:
%   2022-09-08
%       * Initial release



%% Parse arguments

% STATE2ACC(X)
narginchk(1, 1);

% STATE2ACC(___)
% A = STATE2ACC(___)
nargoutchk(0, 1);



%% Algorithm

% Calculate a third of states so we can infer number of position and
% velocity/acceleration states
m = size(x, 1) / 3;

% And hyper slice to preserve higher dimensions
a = hslice(x, 1, ceil(m) + floor(m) + (1:floor(m)));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
