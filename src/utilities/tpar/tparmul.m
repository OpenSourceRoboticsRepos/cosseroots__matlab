function g = tparmul(g1, g2)%#codegen
%% TPARMUL Multiply two transformations
%
% Inputs:
%
%   G1                      7xN or 7x1 array of homogeneous transformations
%                           parameters.
% 
%   G2                      7x1 or 7xN array of homogeneous transformations
%                           parameters.
%
% Outputs:
%
%   G                       7xN array of homogeneous transformations parameters.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-10-05
% Changelog:
%   2022-10-05
%       * Rename to `TPARMUL` to not collide with the Robotics Toolbox'
%       internal implementations of homogeneous transformation matrices
%   2022-08-26
%       * Update H1 documentation
%   2022-08-24
%       * Initial release



%% Parse arguments

% TPARMUL(G1, G2)
narginchk(2, 2);

% TPARMUL(___)
% G = TPARMUL(___)
nargoutchk(0, 1);



%% Algorithm

% Simple as that
g = tmat2tpar(pagemult(tpar2tmat(g1), tpar2tmat(g2)));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
