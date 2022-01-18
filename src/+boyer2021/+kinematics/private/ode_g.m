function dgds = ode_g(rod, s, x, p)%#codegen
%% ODE_G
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
% Date: 2022-01-18
% Changelog:
%   2022-01-18
%       * Split code into two separate functions `ODE_Q` and `ODE_R` for easier
%       re-use of the code with spectral integration
%   2021-12-14
%       * Rename variables of generalized strains to `QE`, `QEDOT`, `QEDDOT`
%       respectively to reduce ambiguity of variable with conventional
%       generalized coordinates Q or with a quaternion Q
%   2021-12-13
%       * Initial release



%% Parse arguments

% ODE_G(ROD, S, X, P)
narginchk(4, 4);

% ODE_G(___)
% DGDS = ODE_G(___)
nargoutchk(0, 1);



%% Algorithm

dgds = [ ...
  ... % d Q / d s
  ode_q(rod, s, x, p) ; ...
  ... % d r / d s
  ode_r(rod, s, x, p) ; ...
];



end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.

