function [f, jf] = gravity(rod, s, g, ~)%#codegen
%% GRAVITY Calculate gravitational forces on the rod
%
% FE = GRAVITY(ROD, S, G, ETA) evaluates the distributed gravitational forces on
% the rod at path coordinate S.
%
% [FE, JF] = GRAVITY(___) also returns the Jacobian of the external force wrt
% G and ETA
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
% Date: 2022-02-14
% Changelog:
%   2022-02-14
%       * Replace homogeneous transformation matrices by their parameter vector.
%       This now makes use of `htp*` instead of `tform*` functions
%       * Remove normalization of quaternions
%   2022-02-11
%       * Ensure quaternions are normalized before using them
%   2022-02-09
%       * Add output argument for Jacobian of gravity forces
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

% F = GRAVITY(___)
% [F, JF] = GRAVITY(___)
nargoutchk(0, 2);

% Number of path coordinates
ns = numel(s);



%% Algorithm

% Number of path coordinates at which we evaluate stuff
ns = numel(s);

% Lever of gravitational force on body
lever_g = [ 0.0 ; 0.0 ; 0.0 ];
% Split transformation of current cross section point into its pieces
% r = g.Translation;
Q = g.Quaternion;
% Obtain transformation between world and body frame
g_bc = htp(Q, repmat(lever_g, 1, ns));

% Gravitational force in world frame
fg = rod.Density * rod.CrossSectionArea * gravity(rod);
% Gravitational moment in world frame
mg = [ 0.0 ; 0.0 ; 0.0 ];
% Gravitational wrench in world frame
wg = repmat([ ...
  mg ; ...
  fg ; ...
], [1, 1, ns]);

% Translate gravitational wrench into body frame and scale with unit mass
f = permute(pagemult(permute(adg(g_bc), [2, 1, 3]), wg), [1, 3, 2]);

% [F, JF] = GRAVITY(___)
if nargout > 1
  % Jacobian of gravitational force
  jf = [ ...
    ... % d / d Q
    [ ...
      zeros(3, 4, ns) ; ...
      permute(sum(permute(quat2rotmjac(Q), [1, 3, 2, 4]) .* permute(wg([4,5,6],:,:), [4, 2, 1, 3]), 3), [1, 2, 4, 3]) ; ...
    ] ...
    ... % d / d r
    , zeros(6, 3, ns) ...
    ... % d / d eta
    , zeros(6, 6, ns) ...
  ];
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
