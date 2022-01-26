function e = integrate_energy(rod, odefcn, y0, mode, varargin)
%% INTEGRATE_ENERGY
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   ODEFCN              Description of argument ODEFCN
%
%   Y0                  Description of argument Y0
%
%   MODE                Description of argument MODE
%
%   VARARGIN            Description of argument VARARGIN
%
% Outputs:
%
%   E                   Description of argument E



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-01-26
% Changelog:
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%   2021-11-30
%       * Initial release



%% Parse arguments

% INTEGRATE_ENERGY(ROD, ODEFCN)
% INTEGRATE_ENERGY(ROD, ODEFCN, Y0)
% INTEGRATE_ENERGY(ROD, ODEFCN, Y0, MODE)
% INTEGRATE_ENERGY(ROD, ODEFCN, Y0, MODE, Name, Value)
narginchk(2, Inf);

% INTEGRATE_ENERGY(___)
% E = INTEGRATE_ENERGY(___)
nargoutchk(0, 1);

% INTEGRATE_ENERGY(ROD, ODEFCN)
% INTEGRATE_ENERGY(ROD, ODEFCN, [], ...)
if nargin < 3 || isempty(y0)
  y0 = 0;
end

% INTEGRATE_ENERGY(ROD, ODEFCN, Y0)
% INTEGRATE_ENERGY(ROD, ODEFCN, Y0, [], ...)
if nargin < 4 || isempty(mode)
  mode = 'ode';
end



%% Algorithm

switch lower(mode)
  case 'ode'
    % Calculate generalized damping formulating it as an ODE-problem
    [~, e] = ode45( ...
        odefcn ...
      , [0, 1] ...
      , y0 ...
      , odeset(varargin{:}) ...
    );
    e = permute(e(end,:), [2, 1]);
  
  otherwise
    % Calculate generalized damping using the standard `INTEGRAL` form
    e = integral( ...
          odefcn ...
        , 0, 1 ...
        , varargin{:} ...
        , 'ArrayValued', true ...
      );
  
end



end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
