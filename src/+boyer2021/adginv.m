function adi = adginv(r, R)%#codegen
%% ADGINV 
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

adi = zeros(6, 6);

Rt = transpose(R);

adi([1,2,3],[1,2,3]) = Rt;
adi([4,5,6],[1,2,3]) = -Rt * vec2skew(r);
adi([4,5,6],[4,5,6]) = Rt;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
