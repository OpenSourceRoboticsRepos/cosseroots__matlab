function e = strain(rod, xk, xe, mode, options)
%% STRAIN
%
% STRAIN(ROD, XK, XE)
%
% STRAIN(ROD, XK, XE, MODE)
%
% STRAIN(ROD, XK, XE, MODE, OPTIONS)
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
%   ES                      Description of argument ES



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
%   2021-12-14
%       * Rename variables of generalized strains to `QE`, `QEDOT`, `QEDDOT`
%       respectively to reduce ambiguity of variable with conventional
%       generalized coordinates Q or with a quaternion Q
%   2021-11-30
%       * Initial release



%% Parse arguments

% STRAIN(ROD, XK, XE)
% STRAIN(ROD, XK, XE, MODE)
% STRAIN(ROD, XK, XE, MODE, OPTIONS)
narginchk(3, 5);

% STRAIN(___)
% E = STRAIN(___)
nargoutchk(0, 1);

% STRAIN(ROD, XK, XE)
if nargin < 4 || isempty(mode)
  mode = [];
end

% STRAIN(ROD, XK, XE, MODE)
if nargin < 5 || isempty(options)
  options = struct();
end



%% Algorithm

e = cosseroots.energy.linear_strain(rod, xk, xe, mode, options) + ...
    + cosseroots.energy.angular_strain(rod, xk, xe, mode, options);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
