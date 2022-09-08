function varargout = forward(rod, tspan, k0, q0, F0, F1, options, solver)%#codegen
%% FORWARD Perform forward dynamics simulation of a rod
%
% [T, Y] = FORWARD(ROD, TSPAN, K0, Q0, F1) returns the solution
% of forward dynamics of a single rod.
%
% FORWARD(___, OPTIONS) passes additional options to the underlying ODE call.
%
% FORWARD(___, OPTIONS, SOLVER) uses ODE solver callback SOLVER rather than the
% default `ODE15S`.
%
% SOL = FORWARD(___) returns a solution structure that can be used with `DEVAL`
% to evaluate the solution at arbitrary points on the integration interval.
%
% Inputs:
%
%   ROD                     Rod object.
%
%   TSPAN                   1x2 array or 1xN array of time integration interval.
%                           Follows the same use as in e.g., ODE15S
% 
%   G00                     7x1 array of initial root cross-section homogeneous
%                           transformation.
% 
%   QE0                     Ex1 array of initial generalized strain positions.
% 
%   ETA00                   6x1 array of initial root cross-section twists.
% 
%   QEDOT0                  Ex1 array of initial generalized strain velocities.
% 
%   F0                      6x1 constant vector or function handle F0 = @(t) ...
%                           providing the external proximal tip force F0 in
%                           world coordinates.
% 
%   F1                      6x1 constant vector or function handle F1 = @(t) ...
%                           providing the external proximal tip force F1 in
%                           world coordinates.
% 
%   OPTIONS                 Options structure.
%                           Default: struct().
%
%   SOLVER                  Solver callback used for time integration.
%                           Default: @ode15s.
%
% Outputs:
%
%   VARARGOUT               Description of argument VARARGOUT
%
% See also:
%   ODE15S ODESET



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-07-28
% Changelog:
%   2022-07-28
%       * Add support for F0
%   2022-05-02
%       * Update function signature to accept new COSSEROOTS.STATE structures
%       make function interface cleaner
%   2022-03-11
%       * Initial release



%% Parse arguments

% FORWARD(ROD, TSPAN, K0, Q0, F0, F1)
% FORWARD(ROD, TSPAN, K0, Q0, F0, F1, OPTIONS)
% FORWARD(ROD, TSPAN, K0, Q0, F0, F1, OPTIONS, SOLVER)
narginchk(6, 8)

% SOL = FORWARD(___)
% [T, Y] = FORWARD(___)
nargoutchk(0, 2);

% FORWARD(ROD, TSPAN, K0, Q0, F0, F1)
if nargin < 7 || isempty(options)
  options = struct();
end

% FORWARD(ROD, TSPAN, K0, Q0, F0, F1, OPTIONS)
if nargin < 8 || isempty(solver)
  solver = @ode15s;
end



%% Algorithm

% Parse options
options = parse_options(options);

% Initial state of simulation
y0 = [ ...
  k2tform(k0(:,1)) ; ...  % 7 x 1
  j2q(q0(:,1))     ; ...  % E x 1
  k2eta(k0(:,1))   ; ...  % 6 x 1
  j2qdot(q0(:,1)   ; ...  % E x 1
];

% Ensure proximal and distal force are function callbacks
F0 = parse_fun(F0);
F1 = parse_fun(F1);
nq = rod.NQ;
Qad = parse_fun(@(t) zeros(nq, 1));

% Add mass matrix to ODE options
options.Mass = @(t, y) cosseroots.dynamics.forward.mass(rod, t, y, struct('F0', F0(t), 'F1', F1(t), 'Qad', Qad(t)));

% And solve
[varargout{1:nargout}] = feval( ...
    solver ...
  , @(t, y) cosseroots.dynamics.forward.rhs(rod, t, y, struct('F0', F0(t), 'F1', F1(t), 'Qad', Qad(t))) ...
  , tspan ...
  , y0 ...
  , odeset(options) ...
);


end


function fun = parse_fun(func)
%% PARSE_FUN



switch isfunction(func)
  % Text string
  case 1
    fun = @(t) feval(func, t);
  
  % Function handle
  case 2
    fun = func;

  % Everything else
  otherwise
    fun = @(t) func;
    
end


end



function options = parse_options(options)
%% PARSE_OPTIONS
%
% [OPTIONS, SOLVER] = PARSE_OPTIONS(OPTIONS) parses options structure OPTIONS
% i.e., merges with defaults and extracts the solver field from it



% No defaults as such
defaults = struct();

% Merge defaults with user-provided options
options = mergestructs(defaults, options);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
