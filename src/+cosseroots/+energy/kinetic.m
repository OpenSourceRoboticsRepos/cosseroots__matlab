function e = kinetic(rod, k, q, mode, options)
%% KINETIC
%
% KINETIC(ROD, K, Q)
%
% KINETIC(ROD, K, Q, MODE)
%
% KINETIC(ROD, K, Q, MODE, OPTIONS)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   K                      Kinematic state structure with fields
%                             g       7x1
%                             eta     6x1
%                             etadot  6x1
%
%   Q                      Joint state structure with fields
%                             q       Ex1
%                             qd      Ex1
%                             qddot   Ex1
%
%   MODE                    Flag how to calculate the energy using either
%                           MATLAB's ODE function or INTEGRAL function. Possible
%                           values are 'ode' or 'integral'.
%                           Default: 'ode'
%
% Outputs:
%
%   EK                      Description of argument EK



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-05-02
% Changelog:
%   2022-05-02
%       * Change function signature to accept a kinematic state structure and a
%       joint state structure
%   2022-03-01
%       * Update H1 documentation
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%   2022-01-24
%       * Update syntax to match object's of class `BOYER2021.BODY.ROD`
%   2021-12-14
%       * Rename variables of generalized strains to `QE`, `QEDOT`, `QEDDOT`
%       respectively to reduce ambiguity of variable with conventional
%       generalized coordinates Q or with a quaternion Q
%   2021-11-30
%       * Initial release



%% Parse arguments

% KINETIC(ROD, K, Q)
% KINETIC(ROD, K, Q, MODE)
% KINETIC(ROD, K, Q, MODE, OPTIONS)
narginchk(3, 5);

% KINETIC(___)
% E = KINETIC(___)
nargoutchk(0, 1);

% KINETIC(ROD, K, Q)
if nargin < 4 || isempty(mode)
  mode = [];
end

% KINETIC(ROD, K, Q, MODE)
if nargin < 5 || isempty(options)
  options = struct();
end



%% Algorithm

% To solve the kinetic energy, we first need the velocities of every
% cross-section of the rod i.e., we need to get the solution of ETA at every S.
% Thus, we reconstruct the rod's state for the given configuration and then
% calculate the kinetic energy
sol = cosseroots.kinematics.reconstruction(rod, k, q);

% Dispatch to private method
e = integrate_energy( ...
    @(s, ~) ode_rhs(rod, s, sol) ...
  , 0 ...
  , mode ...
  , options ...
);



end


function deds = ode_rhs(rod, s, sol)
%% ODE_RHS


% Selector matrix to retrieve only linear strain components
persistent sel
if isempty(sel)
  sel = diag([ 0.0 , 0.0 , 0.0 , 1.0 , 1.0 , 1.0 ]);
end

% Evaluate velocities at current path coordinate
k = cosseroots.state.reconstruction(deval(sol, s));
eta = k.eta;

% And change of velocities
deds = 0.5 .* transpose(eta) * rod.SpatialInertiaMatrix * eta;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
