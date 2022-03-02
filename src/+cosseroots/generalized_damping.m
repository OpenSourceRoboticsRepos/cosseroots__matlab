function Dee = generalized_damping(rod, mode, varargin)%#codegen
%% GENERALIZED_DAMPING 
%
% DEE = GENERALIZED_DAMPING(ROD)
%
% DEE = GENERALIZED_DAMPING(ROD, MODE)
%
% GENERALIZED_DAMPING(___, Name, Value)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   MODE                    Mode to calculate generalized stiffness. Can be one
%                           of the following values (case-insensitive):
%                           "integral"  Using MATLAB's `INTEGRAL` function;
%                           "ode"       Using MATLAB's `ODE45` function.
%
% Outputs:
%
%   DEE                     ExE matrix of generalized damping of the elastic
%                           part of the rod dynamics.
%
% See als:
%   ODE45 INTEGRAL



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
%   2022-01-20
%       * Use `BOYER2021.BASIS` for evaluation of the shape/basis function
%   2021-12-17
%       * Changes of internal variable names to be consistent with other
%       functions
%       * Update H1 documentation
%   2021-11-04
%       * Add argument `MODE`
%       * Add `VARARGIN` to be passed to either `INTEGRAL` or `ODE45` call.
%   2021-10-29
%       * Initial release



%% Parse arguments

% GENERALIZED_DAMPING(ROD)
% GENERALIZED_DAMPING(ROD, Name, Value, ...)
narginchk(1, Inf);

% GENERALIZED_DAMPING(___)
% DEE = GENERALIZED_DAMPING(___)
nargoutchk(0, 1);

% Default integration `MODE`
if nargin < 2 || isempty(mode)
  mode = 'ode';
end



%% Calculate

% Number of generalized coordinates needed for reshaping
nqe = rod.NQe;

switch lower(mode)
  case 'ode'
    % Calculate generalized damping formulating it as an ODE-problem
    [~, Dee] = ode45( ...
        @(s, ~) ode_rhs(rod, s) ...
      , [0, 1] ...
      , zeros(nqe * nqe, 1) ...
      , odeset(varargin{:}) ...
    );
    Dee = permute(Dee(end,:), [2, 1]);
  
  otherwise
    % Calculate generalized damping using the standard `INTEGRAL` form
    Dee = integral( ...
          @(s) ode_rhs(rod, s) ...
        , 0, 1 ...
        , varargin{:} ...
        , 'ArrayValued', true ...
      );
  
end

% Reshape into proper square matrix form
Dee = reshape(Dee, nqe, nqe);


end


function dddx = ode_rhs(rod, s)
%% ODE_RHS


% Evaluate basis function
phi = cosseroots.basis(rod, s);

% Integrand part (in matrix form)
dddx = rod.Length * transpose(phi) * rod.ReducedDampingMatrix * phi;

% Turn integrand into a column vector
dddx = reshape(dddx, [], 1);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
