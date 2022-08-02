function e = integrate_energy(odefcn, y0, mode, options)
%% INTEGRATE_ENERGY
%
% Inputs:
%
%   ODEFCN              ODE-function to integrate using either `ODE45` or
%                       `integral`.
%
%   Y0                  Initial condition of ODE.
%
%   MODE                Flag how to calculate the energy using either MATLAB's
%                       ODE function or INTEGRAL function. Possible values are
%                       'ode' or 'integral'.
%                       Default: 'ode'
%
%   OPTIONS             Options structure for integration method.
%
% Outputs:
%
%   E                   Description of argument E



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-01
% Changelog:
%   2022-03-01
%       * Update H1 documentation
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%   2021-11-30
%       * Initial release



%% Parse arguments

% INTEGRATE_ENERGY(ODEFCN, Y0)
% INTEGRATE_ENERGY(ODEFCN, Y0, MODE)
% INTEGRATE_ENERGY(ODEFCN, Y0, MODE, OPTIONS)
narginchk(2, 4);

% INTEGRATE_ENERGY(___)
% E = INTEGRATE_ENERGY(___)
nargoutchk(0, 1);

% INTEGRATE_ENERGY(ODEFCN, Y0, MODE)
if nargin < 3 || isempty(mode)
  mode = 'ode';
end

% INTEGRATE_ENERGY(ODEFCN, Y0, MODE, OPTIONS)
if nargin < 4 || isempty(options)
  options = struct();
end



%% Algorithm

switch lower(mode)
  case 'ode'
    % Calculate generalized damping formulating it as an ODE-problem
    [~, e] = ode45( ...
        odefcn ...
      , [0 , 1] ...
      , y0 ...
      , odeset(options) ...
    );
    e = permute(e(end,:), [2, 1]);
  
  otherwise
    % Turn structure of options into a cell array
    options = reshape(transpose([ fieldnames(options) , struct2cell(options) ]), 1, []);
    
    % Calculate generalized damping using the standard `INTEGRAL` form
    e = integral( ...
          odefcn ...
        , 0, 1 ...
        , options{:} ...
        , 'ArrayValued', true ...
      );
  
end



end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
