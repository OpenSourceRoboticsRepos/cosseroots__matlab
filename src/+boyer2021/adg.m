function ad = adg(r, R)%#codegen
%% ADG 
%
% Inputs:
%
%   R                   Description of argument R
%
%   R                   Description of argument R
%
% Outputs:
%
%   AD                  Description of argument AD



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2021-10-07
% Changelog:
%   2021-10-07
%       * Initial release



%% Do your code magic here

ad = zeros(6, 6);

ad([1,2,3],[1,2,3]) = R;
ad([4,5,6],[1,2,3]) = vec2skew(r) * R;
ad([4,5,6],[4,5,6]) = R;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
