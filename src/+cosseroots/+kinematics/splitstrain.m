function [k, g] = splitstrain(xi)%#codegen
%% SPLITSTRAIN
%
% [K, G] = SPLITSTRAIN(XI) splits strain vector into angular and linear strain.
%
% Inputs:
%
%   XI                      6xN array of strains to split.
%
% Outputs:
%
%   K                       3xN array of angular strains.
% 
%   G                       3xN array of linear strains.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-01
% Changelog:
%   2022-03-01
%       * Update H1 documentation
%   2022-02-14
%       * Initial release



%% Parse arguments

% SPLITSTRAIN(XI)
narginchk(1, 1);

% [K, G] = SPLITSTRAIN(XI)
nargoutchk(2, 2);

persistent xi2k xi2g

if isempty(xi2k)
  xi2k = [ eye(3, 3) , zeros(3, 3) ];
  xi2g = [ zeros(3, 3) , eye(3, 3) ];
end



%% Algorithm

k = xi2k * xi;
g = xi2g * xi;



end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
