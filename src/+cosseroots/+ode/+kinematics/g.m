function dgds = g(rod, t, s, Q, r, xi, eta, xidot, etadot, xiddot)%#codegen
%% G Differential equation of coordinate transformation with respect to path coordinate
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate G ODE.
% 
%   S                       Nx1 array of path coordinates.
%
%   Q                       4xN array of cross-section quaternions.
%
%   R                       3xN array of positions.
%
%   XI                      6xN array of strain positions.
%
%   ETA                     6xN array of cross-section twists.
%
%   XIDOT                   6xN array of strain velocities.
%
%   ETADOT                  6xN array of cross-section twist velocities.
%
%   XIDDOT                  6xN array of strain accelerations.
%
% Outputs:
%
%   DGDS                    7xN array of changes of cross section configuration
%                           over path coordinate.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-14
% Changelog:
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

% G(ROD, T, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT)
narginchk(10, 10);

% G(___)
% DGDS = G(___)
nargoutchk(0, 1);



%% Algorithm

dgds = [ ...
  ... % d Q / d s
  cosseroots.ode.kinematics.q(rod, t, s, Q, r, xi, eta, xidot, etadot, xiddot) ; ...
  ... % d r / d s
  cosseroots.ode.kinematics.r(rod, t, s, Q, r, xi, eta, xidot, etadot, xiddot) ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
