function dgds = g(s, xk, xd, p)%#codegen
%% G Differential equation of coordinate transformation with respect to path coordinate
%
% DGDS = G(S, XK, XD, P)
%
% Inputs:
%
%   S                       1xN array of path coordinates.
%
%   XK                      Kinematics structure with fields
%                             g       7xN
%                             eta     6xN
%                             etadot  6xN
%
%   XD                      Deformation state structure with fields
%                             xi      ExN
%                             xidot   ExN
%                             xiddot  ExN
%
%   P                       Parameter structure with fields
%                             rod     1x1
%                             time    1x1
%
% Outputs:
%
%   DGDS                    7xN array of changes of cross section configuration
%                           over path coordinate.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-29
% Changelog:
%   2022-08-29
%       * Update H1 documentation with missing dimensions of structure fields
%   2022-05-02
%       * Update function signature to accept new COSSEROOTS.STATE structures
%       make function interface cleaner
%   2022-03-14
%       * Add argument `T`
%   2022-02-03
%       * Update H1 documentation
%       * Move ODE scaling factor `ROD.LENGTH` into each sub-ODE function
%   2022-03-01
%       * Update H1 documentation
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%   2022-01-21
%       * Code cleanup
%   2022-01-20
%       * Move from `private` directory into its own packgae at `boyer2021.ode`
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

% G(S, XK, XD, P)
narginchk(4, 4);

% G(___)
% DGDS = G(___)
nargoutchk(0, 1);



%% Algorithm

dgds = [ ...
  ... % d Q / d s
  cosseroots.ode.kinematics.q(s, xk, xd, p) ; ...
  ... % d r / d s
  cosseroots.ode.kinematics.r(s, xk, xd, p) ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
