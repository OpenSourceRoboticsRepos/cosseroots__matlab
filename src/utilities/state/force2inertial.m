function f = force2inertial(e)%#codegen
%% FORCE2INERTIAL Extract inertial from generalized force state
%
% F = FORCE2INERTIAL(E) extracts inertial forces F from force state E.
%
% Inputs:
%
%   E                       (6+M)xN array of generalized forces.
%
% Outputs:
%
%   F                       6xN array of inertial forces.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-05
% Changelog:
%   2022-09-05
%       * Initial release



%% Parse arguments

% FORCE2INERTIAL(E)
narginchk(1, 1);

% FORCE2INERTIAL(___)
% F = FORCE2INERTIAL(___)
nargoutchk(0, 1);



%% Algorithm

% And hyper slice to preserve higher dimensions
f = hslice(e, 1, 1:6);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
