function [k, g] = splitstrain(xi)%#codegen
%% SPLITSTRAIN
%
% [K, G] = SPLITSTRAIN(XI) splits strain vector into angular and linear strain.
%
% Inputs:
%
%   XI                      6xS array of strains to split.
%
% Outputs:
%
%   K                       3xS array of angular strains.
% 
%   G                       3xS array of linear strains.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-22
% Changelog:
%   2022-08-22
%       * Replace persistent variables with using `HSLICE` for proper higher
%       dimensional splitting
%   2022-03-01
%       * Update H1 documentation
%   2022-02-14
%       * Initial release



%% Parse arguments

% SPLITSTRAIN(XI)
narginchk(1, 1);

% [K, G] = SPLITSTRAIN(XI)
nargoutchk(2, 2);



%% Algorithm

k = hslice(xi, 1, [1,2,3]);
g = hslice(xi, 1, [4,5,6]);



end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
