function M = mass(rod, t, xk, xe, p)%#codegen
%% MASS 
%
% M = MASS(ROD, T, XK, XE, P)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time for which to calculate right hand side.
%
%   XK                      Kinematic state structure with fields
%                             g       7x1
%                             eta     6x1
%                             etadot  6x1
%
%   XE                      Joint state structure with fields
%                             q       Ex1
%                             qd      Ex1
%                             qddot   Ex1
%
%   P                       Parameter structure with fields
%                             rod     Rod object
%                             F1      6x1 distal force in body frame
%
% Outputs:
%
%   M                       (6+E)x(6+E) mass matrix of system.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-05-02
% Changelog:
%   2022-05-02
%       * Update function signature to accept new COSSEROOTS.STATE structures
%       make function interface cleaner
%   2022-03-15
%       * Fix wrong assignment of outputs of `LAGRANGIAN` function
%       * Source code formatting
%   2022-03-11
%       * Change behavior of function to match with other ODE functions in that
%       it now returns the mass-matrix of the second-order forward dynamics ODE.
%       * Update H1 documentation: fix help for dimensions of inputs/outputs
%       * Update function syntax to match that of other ODE functions
%       * Replace all occurences of `HTP*` with `TFORM*` to stay consistent with
%       MATLAB's robotics toolbox
%   2022-03-01
%       * Update H1 documentation
%   2022-02-14
%       * Replace homogeneous transformation matrices by their parameter vector.
%       This now makes use of `htp*` instead of `tform*` functions
%   2022-02-11
%       * Add Todo section
%       * Ensure quaternions are normalized before using them
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%       * Replace `BOYER2021.CART2TFORM` by `CART2TFORM`
%   2022-01-21
%       * Move into package `BOYER2021.ODE.DYNAMICS`
%       * Rename to `MASS`
%       * Change function signature and replace single argument `QAD` with
%       parameter vector `P`
%   2021-12-14
%       * Rename variables of generalized strains to `QE`, `QEDOT`, `QEDDOT`
%       respectively to reduce ambiguity of variable with conventional
%       generalized coordinates Q or with a quaternion Q
%   2021-11-30
%       * Update to new order of arguments
%       * Update to common syntax and replace tuple `(Q0, R0)` with `G0`
%   2021-11-15
%       * Better structuring and sectioning of code
%   2021-11-12
%       * Initial release
% Todo:
%   * Add support for using F0 and Qad in a forward-dynamics simulation



%% Parse arguments

% RHS(ROD, T, XK, XE, P)
narginchk(5, 5);

% MASS(___)
% M = MASS(___)
nargoutchk(0, 1);



%% Algorithm

% Call the inverse NE algorithm to calculate the system's mass matrix
[~, ~, M] = cosseroots.dynamics.lagrangian(rod, t, xk, xe, p.F1);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
