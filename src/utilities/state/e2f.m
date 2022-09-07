function f = e2f(e)%#codegen
%% E2F Extract forces from generalized force-actuation state
%
% F = E2F(E) extracts forces F from generalized force-actuation state E.
%
% Inputs:
%
%   E                       (6+M)xN array of generalized force-actuations.
%
% Outputs:
%
%   F                       6xN array of forces.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-05
% Changelog:
%   2022-09-05
%       * Initial release



%% Parse arguments

% E2F(E)
narginchk(1, 1);

% E2F(___)
% F = E2F(___)
nargoutchk(0, 1);



%% Algorithm

% And hyper slice to preserve higher dimensions
f = hslice(e, 1, [1,2,3,4,5,6]);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
