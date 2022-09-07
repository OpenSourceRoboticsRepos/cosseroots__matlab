function qa = e2qa(e)%#codegen
%% FQA2F Extract actuation from generalized force-actuation state
%
% QA = FQA2F(E) extracts actuation QA from force-actuation state E.
%
% Inputs:
%
%   E                       (6+M)xN array of generalized force-actuations.
%
% Outputs:
%
%   QA                       MxN array of actuation.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-05
% Changelog:
%   2022-09-05
%       * Initial release



%% Parse arguments

% FQA2F(E)
narginchk(1, 1);

% FQA2F(___)
% QA = FQA2F(___)
nargoutchk(0, 1);



%% Algorithm

% And hyper slice to preserve higher dimensions
qa = hslice(e, 1, 7:size(e, 1));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
