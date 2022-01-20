function dqads = qa(rod, s, x, p)%#codegen
%% QA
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
%   DQADS                   Description of argument DQADS



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-01-20
% Changelog:
%   2022-01-20
%       * Move from `private` directory into its own packgae at `boyer2021.ode`
%   2021-12-13
%       * Initial release



%% Parse arguments

% QA(ROD, S, X, P)
narginchk(4, 4);

% QA(___)
% DQADS = QA(___)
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

