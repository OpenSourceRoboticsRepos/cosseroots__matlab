function f = void(~, ~, s, ~, ~)%#codegen
%% VOID Calculate zero-forces on the rod
%
% F = VOID(ROD, T, S, G, ETA) evaluates a void-force on the rod at path
% coordinate S. This force equals to zero.
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to calculate voiding forces.
%
%   S                       1xN path coordinate at which voiding forces are
%                           being evaluated.
% 
%   G                       4x4xN homogeneous transformation matrix of the
%                           cross-sections at S.
% 
%   ETA                     6xN vector of cross-section twists at S.
%
% Outputs:
%
%   F                       6xN vector of voiding forces along path S.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-14
% Changelog:
%   2022-03-14
%       * Add argument `T`
%       * Fix H1 documentation
%       * Fix `NARGOUTCHK`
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

% VOID(ROD, T, S, G, ETA)
narginchk(5, 5);

% F = VOID(___)
nargoutchk(0, 1);



%% Algorithm

% No force applied, so F is equal to all zeros
f = zeros(6, numel(s));


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
