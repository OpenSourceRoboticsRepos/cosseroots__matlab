function p = kin2pos(x)%#codegen
%% KIN2POS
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

% KIN2POS(X)
narginchk(1, 1);

% KIN2POS(___)
% P = KIN2POS(___)
nargoutchk(0, 1);



%% Algorithm

% Calculate a third of states so we can infer number of position and
% velocity/acceleration states. Then, hyper slice to preserve higher dimensions
p = hslice(x, 1, 1:ceil(size(x, 1)/3));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
