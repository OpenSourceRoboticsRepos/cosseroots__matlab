function dqads = ode_qa(rod, s, x, p)%#codegen
%% ODE_QA
%
% Inputs:
%
%   ROD                     Description of argument ROD
% 
%   S                       Description of argument S
% 
%   X                       Description of argument X
% 
%   P                       Description of argument P
%
% Outputs:
%
%   DGDS                    Description of argument DGDS



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2021-12-13
% Changelog:
%   2021-12-13
%       * Initial release



%% Parse arguments

% ODE_QA(ROD, S, X, P)
narginchk(4, 4);

% ODE_QA(___)
% DQADS = ODE_QA(___)
nargoutchk(0, 1);



%% Algorithm

% Unpack state vector into separate variables
[~, Ls] = unbundle(x, 4 +3 + 6 + 6, 6);

% Evaluate basis functions
phi = rod.Basis(rod, s);

% Change of state
dqads = -transpose(rod.B * phi) * Ls;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.

