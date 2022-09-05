function f = ve2f(ve)%#codegen
%% VE2F Extract variation of forces from variation of generalized force-actuation state
%
% F = VE2F(VE) extracts variation of forces F from variation of generalized
% force-actuation state VE.
%
% Inputs:
%
%   VE                      (6+M)xVxN array of variation of generalized
%                           force-actuations.
%
% Outputs:
%
%   F                       6xvXN array of forces.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-05
% Changelog:
%   2022-09-05
%       * Initial release



%% Parse arguments

% VE2F(VE)
narginchk(1, 1);

% VE2F(___)
% F = VE2F(___)
nargoutchk(0, 1);



%% Algorithm

% And hyper slice to preserve higher dimensions
f = hslice(ve, 1, [1,2,3,4,5,6]);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
