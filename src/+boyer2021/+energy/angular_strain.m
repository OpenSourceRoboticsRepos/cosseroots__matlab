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
%   ROD                 Description of argument ROD
%
%   Y                   Rod state as [ Q0 , R0 , Q , ETA0 , DQ ]
%
%   MODE                Description of argument MODE
%
% Outputs:
%
%   ESA                 Description of argument ESA



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2021-11-30
% Changelog:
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

% Number of generalized coordinates to extract Q, QDOT, QDDOT from X
nq = rod.NQ;

% Split ODE parameters into separate variables
[~, q, ~, qdot] = unbundle(y, 3 + 4, nq, 6, nq);

% Calculate strains
e = boyer2021.kinematics.strains(rod, s, q, qdot);

% And change of strains
deds = 0.5 .* sel * transpose(e) * rod.Ha * e;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
