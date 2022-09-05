function tc = totalcurvature(rod, q, mode, varargin)
%% TOTALCURVATURE Calculate the total curvature of a deformed rod.
%
% TC = TOTALCURVATURE(ROD, Q) calculates total curvature TC for the given rod
% ROD and its elastic coordinates Q.
%
% TOTALCURVATURE(ROD, Q, MODE) use integration mode MODE to calculate the total
% curvature integral.
%
% TOTALCURVATURE(___, Name, Value) passes additional name/vaue pairs to the
% underlying `ODE` or `INTEGRAL` function call.
%
% Inputs:
%
%   ROD                     Rod object.
% 
%   Q                      Ex1 array of elastic coordinates of rod.
%
%   MODE                    Mode to calculate the total curvature. Can be one
%                           of the following values (case-insensitive):
%                           "integral"  Using MATLAB's `INTEGRAL` function;
%                           "ode"       Using MATLAB's `ODE45` function.
%
% Outputs:
%
%   TC                      6x1 array of total curvatures of rod.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-04-11
% Changelog:
%   2022-04-11
%       * Initial release



%% Parse arguments

% TOTALCURVATURE(ROD, Q)
% TOTALCURVATURE(ROD, Q, MODE)
% TOTALCURVATURE(___, Name, Value, ...)
narginchk(2, Inf);

% TOTALCURVATURE(___)
% TC = TOTALCURVATURE(___)
nargoutchk(0, 1);

% TOTALCURVATURE(ROD, Q)
% TOTALCURVATURE(___, Name, Value, ...)
if nargin < 3 || isempty(mode)
  mode = 'ode';
end



%% Algorithm

switch lower(mode)
  case 'ode'
    % Solve integral over curvature numerically
    [~, tc] = ode45( ...
        @(s, ~) ode_rhs(rod, s, q) ...
      , [0, 1] ...
      , zeros(6, 1) ...
      , odeset(varargin{:}) ...
    );
    tc = permute(tc(end,:), [2, 1]);

  case 'integral'
    % Solve integral over curvature numerically
    tc = integral( ...
        @(s) ode_rhs(rod, s, q) ...
      , 0, 1 ...
      , varargin{:} ...
      , 'ArrayValued', true ...
    );

end


end


function dkds = ode_rhs(rod, s, q)
%% ODE_RHS



dkds = rod.Length * ( cosseroots.kinematics.strains(rod, s, q) - rod.ReferenceStrain );

end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
