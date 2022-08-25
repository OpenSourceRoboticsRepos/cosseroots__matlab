function g = tformdiv(g1, g2)
%% TFORMDIV Divide two transformation matrices
%
% G = TFORMDIV(G1, G2) calculates G = G1 * inv(G2)
%
% Inputs:
%
%   G1                      7xN array of homogeneous transformations.
% 
%   G2                      7xM array of homogeneous transformations.
%
% Outputs:
%
%   G                       7xN array of homogeneous transformations.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-24
% Changelog:
%   2022-08-24
%       * Initial release



%% Parse arguments



%% Algorithm

% Simple as that
g = tmat2tform(pagemult(tform2tmat(g1), tform2tmat(tform2inv(g2))));



end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
