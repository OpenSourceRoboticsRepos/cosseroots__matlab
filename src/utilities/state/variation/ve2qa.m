function qa = ve2qa(ve)%#codegen
%% FQA2F Extract variatio of actuation from variation of generalized force-actuation state
%
% QA = FQA2F(VE) extracts variatio of actuation QA from variation of
% force-actuation state VE.
%
% Inputs:
%
%   VE                      (6+M)xVxN array of variation of generalized
%                           force-actuations.
%
% Outputs:
%
%   QA                       MxVxN array of actuation.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-05
% Changelog:
%   2022-09-05
%       * Initial release



%% Parse arguments

% FQA2F(VE)
narginchk(1, 1);

% FQA2F(___)
% QA = FQA2F(___)
nargoutchk(0, 1);



%% Algorithm

% And hyper slice to preserve higher dimensions
qa = hslice(ve, 1, 7:size(ve, 1));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
