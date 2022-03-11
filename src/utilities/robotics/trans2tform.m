function g = trans2tform(p)%#codegen
%% TRANS2TFORM
%
% G = TRANS2TFORM(P)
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

% TRANS2TFORM(P)
narginchk(1, 1);

% TRANS2TFORM(___)
% G = TRANS2TFORM(___)
nargoutchk(0, 1);



%% Algorithm

% Ensure P is a column vector
p = reshape(p, 3, []);

% Create the transformations
g = tform(repmat(quatunit(), 1, size(p, 2)), p);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
