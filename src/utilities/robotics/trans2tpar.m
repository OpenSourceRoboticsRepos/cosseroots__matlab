function g = trans2tpar(p)%#codegen
%% TRANS2TPAR
%
% G = TRANS2TPAR(P)
%
% Inputs:
%
%   P                       3xN array of translation vectors.
%
% Outputs:
%
%   G                       7xN array of homogeneous transformations.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-11
% Changelog:
%   2022-03-11
%       * Initial release



%% Parse arguments

% TRANS2TPAR(P)
narginchk(1, 1);

% TRANS2TPAR(___)
% G = TRANS2TPAR(___)
nargoutchk(0, 1);



%% Algorithm

% Ensure P is a column vector
p = reshape(p, 3, []);

% Create the transformations
g = tpar(repmat(quatzeros(), 1, size(p, 2)), p);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
