function [f, jf] = void(~, s, ~, ~)%#codegen
%% VOID Calculate zero-forces on the rod
%
% FE = VOID(ROD, S, G, ETA) evaluates a void-force on the rod at path coordinate
% S. This force equals to zero.
%
% Inputs:
%
%   ROD                     Rod object.
% 
%   S                       Path coordinate at which the external forces are
%                           being evaluated.
% 
%   G                       4x4 homogeneous transformation matrix of the
%                           cross-sections at S.
% 
%   ETA                     6x1 vector of cross-section twists at S.
%
% Outputs:
%
%   FE                      6x1 vector of gravitational wrench at path
%                           coordinate S.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-01
% Changelog:
%   2022-03-01
%       * Update H1 documentation
%   2022-02-09
%       * Add output argument for Jacobian of void forces
%   2022-02-01
%       * Vectorize function
%       * Re-add argument `S`
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%       * Initial release



%% Parse arguments

% VOID(ROD, S, G)
% VOID(ROD, S, G, ETA)
narginchk(3, 4);

% FE = VOID(___)
nargoutchk(0, 2);



%% Algorithm
% Number of path coordinates
ns = numel(s);

% No force applied, so F is equal to all zeros
f = zeros(6, ns);
jf = zeros(6, 13, ns);



end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
