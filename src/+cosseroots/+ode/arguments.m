function [options, solver, config] = arguments(options)
%% ARGUMENTS Parse COSSEROOTS ODE-solver arguments
%
% [OPTIONS, SOLVER, CONFIG] = ARGUMENTS(OPTIONS)
%
% Inputs:
%
%   OPTIONS                 Structure of ODE solver arguments.
%
% Outputs:
%
%   OPTIONS                 Structure of options for any odeXY solver.
%
%   SOLVER                  ODE solver to use.
% 
%   CONFIG                  Structure of configuration for COSSEROOTS ODE
%                           solvers.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-04-21
% Changelog:
%   2022-04-21
%       * Initial release



%% Parse arguments

% ARGUMENTS(OPTIONS)
narginchk(1, 1);

% [OPTIONS, CONFIG, SOLVER] = ARGUMENTS(___)
nargoutchk(3, 3);



%% Algorithm

% Configuration structure
config = struct();
% Default solver callback
solver = @ode45;

% Move solver field from OPTIONS to CONFIG
if isfield(options, 'Solver')
  solver = options.Solver;
  options = rmfield(options, 'Solver');
  
end

% Ensure solver is a callback function
if isstring(solver)
  solver = str2func(solver);

end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
