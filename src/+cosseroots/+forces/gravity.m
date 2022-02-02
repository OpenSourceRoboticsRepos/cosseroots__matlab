function f = gravity(rod, s, g, ~)%#codegen
%% GRAVITY Calculate gravitational forces on the rod
%
% FE = GRAVITY(ROD, S, G, ETA) evaluates the distributed gravitational forces on
% the rod at path coordinate S.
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
% Date: 2022-02-01
% Changelog:
%   2022-02-01
%       * Vectorize function
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%       * Replace `BOYER2021.ADGINV` by `ADGINV`
%       * Update to use a 3x1 external force vector instead of a 6x1 vector.
%       This function now uses the `GRAVITY(BODY)` function to evaluate the
%       vector of gravity to calculate the gravitational forces
%   2022-01-24
%       * Update syntax to match object's of class `BOYER2021.BODY.ROD`
%   2022-01-21
%       * Code cleanup
%   2021-12-15
%       * Initial release



%% Parse arguments

% GRAVITY(ROD, S, G)
% GRAVITY(ROD, S, G, ETA)
narginchk(3, 4);

% FE = GRAVITY(___)
nargoutchk(0, 1);

% Number of path coordinates
ns = numel(s);



%% Algorithm

% Gravitational force on rod at current path coordinate with given
% transformation
lever_fg = [ 0.0 ; 0.0 ; 0.0 ];
fg = gravity(rod);
wg = cross(lever_fg, fg);

% f = adginv(g) * ( rod.Density * rod.CrossSectionArea * [ wg; fg ] );
f = rod.Density * rod.CrossSectionArea * permute(pagemult(adginv(g), repmat([ wg ; fg ], 1, 1, ns)), [1, 3, 2]);



end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
