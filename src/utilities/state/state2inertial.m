function fi = state2inertial(f)%#codegen
%% STATE2INERTIAL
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

% STATE2INERTIAL(F)
narginchk(1, 1);

% STATE2INERTIAL(___)
% FI = STATE2INERTIAL(___)
nargoutchk(0, 1);



%% Algorithm

% Entries 1 through 6 are the inertial forces
fi = hslice(f, 1, 1:6);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
