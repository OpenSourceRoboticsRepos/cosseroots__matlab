function e = angular_strain(rod, xk, xe, mode, options)
%% ANGULAR_STRAIN
%
% ANGULAR_STRAIN(ROD, XK, XE)
%
% ANGULAR_STRAIN(ROD, XK, XE, MODE)
%
% ANGULAR_STRAIN(ROD, XK, XE, MODE, OPTIONS)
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

% ANGULAR_STRAIN(ROD, XK, XE)
% ANGULAR_STRAIN(ROD, XK, XE, MODE)
% ANGULAR_STRAIN(ROD, XK, XE, MODE, OPTIONS)
narginchk(3, 5);

% ANGULAR_STRAIN(___)
% E = ANGULAR_STRAIN(___)
nargoutchk(0, 1);

% ANGULAR_STRAIN(ROD, XK, XE)
if nargin < 4 || isempty(mode)
  mode = [];
end

% ANGULAR_STRAIN(ROD, XK, XE, MODE)
if nargin < 5 || isempty(options)
  options = struct();
end



%% Algorithm

% Dispatch to private method
e = integrate_energy( ...
    @(s, ~) ode_rhs(rod, s, xk, xe) ...
  , 0 ...
  , mode ...
  , options ...
);



end


function deds = ode_rhs(rod, s, xk, xe)
%% ODE_RHS


% Selector matrix to retrieve only angular strain components
persistent sel
if isempty(sel)
  sel = diag([ 1.0 , 1.0 , 1.0 , 0.0 , 0.0 , 0.0 ]);
end

% Calculate strains
xi = cosseroots.kinematics.strains(rod, s, xe.q);

% And change of strains
deds = 0.5 .* sel * transpose(xi) * rod.ReducedHookeanMatrix * xi;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
