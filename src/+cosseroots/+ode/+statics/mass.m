function M = mass(rod, t, qe, p)%#codegen
%% MASS
%
% MASS(ROD, T, QE, P)
%
% Inputs:
%
%   ROD                     Rod object.
% 
%   T                       Scalar time for which to calculate mass matrix.
% 
%   QE                      Nx1 vector of elastic positions.
% 
%   P                       Parameter vector of ODE defined as P = [ G0 ; F1 ].
%
% Outputs:
%
%   M                       NQExNQE mass matrix of quasi-statics ODE equal to
%                           the rod's damping matrix.
%
% See also:
%   COSSEROOTS.ODE.STATICS.RHS COSSEROOTS.STATICS.ODE COSSEROOTS.DYNAMICS.IDM



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-01
% Changelog:
%   2022-03-01
%       * Update H1 documentation
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%   2022-01-24
%       * Update syntax to match object's of class `BOYER2021.BODY.ROD`
%   2022-01-21
%       * Initial release



%% Parse arguments

% MASS(ROD, T, QE, P)
narginchk(4, 4);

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

