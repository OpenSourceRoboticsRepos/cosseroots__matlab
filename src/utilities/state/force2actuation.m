function qa = force2actuation(e)%#codegen
%% FORCE2ACTUATION Extract actuation from generalized force state
%
% QA = FORCE2ACTUATION(E) extracts actuation forces QA from force state E.
%
% Inputs:
%
%   E                       (6+M)xN array of generalized forces.
%
% Outputs:
%
%   QA                       MxN array of actuation forces QA.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-05
% Changelog:
%   2022-09-05
%       * Initial release



%% Parse arguments

% FORCE2ACTUATION(E)
narginchk(1, 1);

% FORCE2ACTUATION(___)
% QA = FORCE2ACTUATION(___)
nargoutchk(0, 1);



%% Algorithm

% And hyper slice to preserve higher dimensions
qa = hslice(e, 1, 7:size(e, 1));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
