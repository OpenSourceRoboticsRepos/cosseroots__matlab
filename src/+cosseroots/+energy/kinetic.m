function e = kinetic(rod, y, varargin)
%% KINETIC
%
% KINETIC(ROD, Y)
%
% KINETIC(ROD, Y, MODE)
%
% KINETIC(___, Name, Value)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   Y                       Rod state as [ G0 , QE , ETA0 , QEDOT ]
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
% Date: 2022-03-01
% Changelog:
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

narginchk(2, Inf);

nargoutchk(0, 1);



%% Algorithm

% To solve the kinetic energy, we first need the velocities of every
% cross-section of the rod i.e., we need to get the solution of ETA at every S.
% Thus, we reconstruct the rod's state for the given configuration and then
% calculate the kinetic energy
nqe = rod.NQe;
[g0, qe, eta0, qedot] = unbundle(y, 4 + 3, nqe, 6, nqe);
sol = cosseroots.kinematics.reconstruction(rod, g0, qe, eta0, qedot);

% Dispatch to private method
e = integrate_energy( ...
    rod ...
  , @(s, ~) ode_rhs(rod, s, sol) ...
  , 0 ...
  , varargin{:} ...
);



end


function deds = ode_rhs(rod, s, sol)
%% ODE_RHS


% Selector matrix to retrieve only linear strain components
persistent sel
if isempty(sel)
  sel = diag([ 0.0 , 0.0 , 0.0 , 1.0 , 1.0 , 1.0 ]);
end

% Number of generalized coordinates to extract QE, QEDOT, QEDDOT from X
nqe = rod.NQe;

% Evaluate velocities at current path coordinate
eta = deval(sol, s, 4 + 3 + nqe + [1,2,3,4,5,6]);

% And change of velocities
deds = 0.5 .* transpose(eta) * rod.MassMatrix * eta;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
