function M = mass(rod, ~, ~, ~, ~)%#codegen
%% MASS
%
% MASS(ROD, T, XK, XE, F1)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time for which to calculate mass matrix.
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
%   F1                      6x1 vector of distal rod forces in body frame.
%
% Outputs:
%
%   M                       ExE mass matrix of quasi-statics ODE equal to the
%                           rod's damping matrix.
%
% See also:
%   COSSEROOTS.ODE.STATICS.RHS COSSEROOTS.STATICS.ODE COSSEROOTS.DYNAMICS.IDM



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-05-02
% Changelog:
%   2022-05-02
%       * Update function signature to accept new COSSEROOTS.STATE structures
%       make function interface cleaner
%   2022-03-15
%       * Source code formatting
%   2022-03-11
%       * Change arguments to `Q, R, QE, F1` to be in line with other ODE
%       functions
%   2022-03-01
%       * Update H1 documentation
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%   2022-01-24
%       * Update syntax to match object's of class `BOYER2021.BODY.ROD`
%   2022-01-21
%       * Initial release



%% Parse arguments

% MASS(ROD, T, XK, XE, F1)
narginchk(5, 5);

% MASS(___)
% M = MASS(___)
nargoutchk(0, 1);



%% Algorithm

% Simple as this
M = 1e-3 * rod.GeneralizedStiffnessMatrix;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
