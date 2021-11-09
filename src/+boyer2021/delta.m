function d = delta(idx, dim)%#codegen
%% DELTA 
%
% Inputs:
%
%   IDX                 Description of argument IDX
%
%   DIM                 Description of argument DIM
%
% Outputs:
%
%   D                   Description of argument D



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2021-10-07
% Changelog:
%   2021-10-07
%       * Initial release



%% Do your code magic here

d = zeros(dim, 1);
d(idx) = 1;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
