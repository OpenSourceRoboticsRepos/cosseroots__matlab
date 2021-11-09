function q = ode(rod, F1, n, q0, varargin)
%% ODE 
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   N                   Description of argument N
%
%   Q0                  Description of argument Q0
%
% Outputs:
%
%   Q                   Description of argument Q



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2021-10-20
% Changelog:
%   2021-10-20
%       * Initial release



%% Parse arguments

% ODE(ROD, N)
% ODE(ROD, N, Q0)
% ODE(___, Name, Value)
narginchk(2, Inf);

% ODE(___)
% Q = ODE(___)
nargoutchk(0, 1);

% Default initial guess
if nargin < 3 || isempty(q0)
%   q0 = 1e-6 * ( rand(rod.NQ, 1) - 0.5 );
  q0 = zeros(rod.NQ, 1);
  
end



%% Solve thing

%%% Initialize ODE options
oopts = odeset();
% Mass matrix
% oopts.Mass = 1e-3 * rod.Kee;

% Tracking of initial states
y0seq = zeros(rod.NQ, n + 1);
y0seq(:,1) = q0;

% Total time of integration
T = 5;
% Timespan of load increase
dt = 1.00;

hf = figure();
tiledlayout('flow', 'Padding', 'compact', 'TileSpacing', 'compact');

% Integrate ODE until a static state is achieved
for in = 0:n
  % Get correct initial state
  y0 = y0seq(:,in + 1);
  
  % Integrate damped statics equation
  [t, y] = ode45( ...
    @(t_, y_) boyer2021.statics.ode_rhs( ...
        rod ...
      , t_ ...
      , y_ ...
      , lerp( ...
          limit((in - 1) / n, 0, 1) ...
        , limit(in / n, 0, 1) ...
        , limit(t_ / dt, 0, 1) ...
      ) .* F1 ...
    ) ...
    , [0, T] ...
    , y0 ...
    ... % ODE options merged with user-supplied options
    , odeset(oopts, varargin{:}) ...
  );
  
  nexttile();
  plot(t, y);
  title(sprintf('$%d / %d$', in + 1, n + 1), 'Interpreter', 'latex');
  drawnow();
  
  % Update new initial state from current initial state
  y0seq(:,in + 2) = y(end,:);
  
end

% And take last value
q = y0seq(:,end);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
