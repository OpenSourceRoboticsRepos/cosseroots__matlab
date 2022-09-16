function fa = state2actuation(f)%#codegen
%% STATE2ACTUATION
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

% STATE2ACTUATION(F)
narginchk(1, 1);

% STATE2ACTUATION(___)
% FA = STATE2ACTUATION(___)
nargoutchk(0, 1);



%% Algorithm

% Everything past the 6th entry in the state vector is an actuation force
fa = hslice(f, 1, 7:size(f, 1));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
