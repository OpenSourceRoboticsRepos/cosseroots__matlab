function g = tformmult(g1, g2)%#codegen
%% TFORMMULT Multiply two transformations
%
% Inputs:
%
%   G1                      7xN or 7x1 array of homogeneous transformations.
% 
%   G2                      7x1 or 7xN array of homogeneous transformations.
%
% Outputs:
%
%   G                       7xN array of homogeneous transformations.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-266
% Changelog:
%   2022-08-26
%       * Update H1 documentation
%   2022-08-24
%       * Initial release



%% Parse arguments

% TFORMMULT(G1, G2)
narginchk(2, 2);

% TFORMMULT(___)
% G = TFORMMULT(___)
nargoutchk(0, 1);



%% Algorithm

% Simple as that
g = tmat2tform(pagemult(tform2tmat(g1), tform2tmat(g2)));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
