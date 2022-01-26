function M = mass(rod, t, qe, p)%#codegen
%% MASS
%
% MASS(ROD, T, QE, P)
%
% Inputs:
%
%   ROD                     Description of argument ROD
% 
%   T                       Description of argument T
% 
%   QE                      Description of argument QE
% 
%   P                       Description of argument P
%
% Outputs:
%
%   M                       Description of argument M
%
% See also:
%   COSSEROOTS.ODE.STATICS.RHS COSSEROOTS.STATICS.ODE COSSEROOTS.DYNAMICS.IDM



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-01-26
% Changelog:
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

