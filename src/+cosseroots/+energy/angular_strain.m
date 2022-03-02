function e = angular_strain(rod, y, varargin)
%% ANGULAR_STRAIN
%
% ANGULAR_STRAIN(ROD, Y)
%
% ANGULAR_STRAIN(ROD, Y, MODE)
%
% ANGULAR_STRAIN(___, Name, Value)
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
%   ESA                     Description of argument ESA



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

% Dispatch to private method
e = integrate_energy( ...
    rod ...
  , @(s, ~) ode_rhs(rod, s, y) ...
  , 0 ...
  , varargin{:} ...
);



end


function deds = ode_rhs(rod, s, y)
%% ODE_RHS


% Selector matrix to retrieve only angular strain components
persistent sel
if isempty(sel)
  sel = diag([ 1.0 , 1.0 , 1.0 , 0.0 , 0.0 , 0.0 ]);
end

% Number of generalized coordinates to extract QE, QEDOT, QEDDOT from X
nqe = rod.NQe;

% Split ODE parameters into separate variables
[~, qe, ~, qedot] = unbundle(y, 3 + 4, nqe, 6, nqe);

% Calculate strains
e = cosseroots.kinematics.strains(rod, s, qe, qedot);

% And change of strains
deds = 0.5 .* sel * transpose(e) * rod.ReducedHookeanMatrix * e;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
