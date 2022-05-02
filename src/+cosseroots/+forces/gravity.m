function f = gravity(rod, ~, s, g, ~)%#codegen
%% GRAVITY Calculate gravitational forces on the rod
%
% FE = GRAVITY(ROD, T, S, G, ETA) evaluates the distributed gravitational forces on
% the rod at path coordinate S.
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to calculate graviational
%                           forces.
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
% Date: 2022-05-02
% Changelog:
%   2022-05-02
%       * Update function signature to accept new COSSEROOTS.STATE structures
%       make function interface cleaner
%       * Calculate gravitational forces now in body frame rather than world
%       frame
%   2022-03-14
%       * Add argument `T`
%   2022-03-01
%       * Update H1 documentation
%   2022-02-22
%       * Remove output or Jacobian of gravitationa lforces on rod
%       * Adjust for new convention that all forces are to be expressed in world
%       frame and converted into body frame by the using function (if necessary)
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

% GRAVITY(ROD, T, S, G)
% GRAVITY(ROD, T, S, G, ETA)
narginchk(4, 5);

% F = GRAVITY(___)
% [F, JF] = GRAVITY(___)
nargoutchk(0, 2);



%% Algorithm

% Number of path coordinates at which we evaluate stuff
ns = numel(s);

% Local transformation from global to body frame
adgd = adg(quat2tform(tform2quat(g)));

% Gravitational force in world frame
fg = rod.Density * rod.CrossSectionArea * gravity(rod);

% Gravitational moment in world frame
mg = [ 0.0 ; 0.0 ; 0.0 ];

% Gravitational wrench in body frame
f = permute( ...
    pagemult( ...
        permute( ...
            adgd ...
          , [2, 1, 3] ...
          ) ...
        , permute( ...
            repmat([ ...
                mg ; ...
                fg ; ...
              ] ...
            , [1, ns] ...
          ) ...
        , [1, 3, 2] ...
      ) ...
    ) ...
  , [1, 3, 2] ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
