function qe = ode(rod, qe0, F1, n, varargin)
%% ODE 
%
% QE = ODE(ROD)
%
% QE = ODE(ROD, QE0)
%
% QE = ODE(ROD, QE0, F1)
%
% QE = ODE(ROD, QE0, F1, N)
%
% QE = ODE(___, Name, Value)
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   QE0                 Description of argument QE0
%
%   F1                  Description of argument F1
%
%   N                   Description of argument N
%
% Outputs:
%
%   QE                  Description of argument QE
%
% See also:
%   BOYER2021.STATICS.ODE_RHS BOYER2021.STATICS.FSOLVE



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2021-12-14
% Changelog:
%   2021-12-14
%       * Rename variables of generalized strains to `QE`, `QEDOT`, `QEDDOT`
%       respectively to reduce ambiguity of variable with conventional
%       generalized coordinates Q or with a quaternion Q
%   2021-11-30
%       * Update to new order of arguments
%       * Unify arguments with `BOYER2021.STATICS.FSOLVE`
%   2021-10-20
%       * Initial release



%% Parse arguments

% ODE(ROD, QE0)
% ODE(ROD, QE0, F1)
% ODE(ROD, QE0, F1, N)
% ODE(___, Name, Value)
narginchk(2, Inf);

% ODE(___)
% QE = ODE(___)
nargoutchk(0, 1);

% ODE(ROD)
if nargin < 2 || isempty(qe0)
  qe0 = zeros(rod.NQe, 1);
  
end

% ODE(ROD, QE0)
if nargin < 3 || isempty(F1)
  F1 = [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ];
end

% ODE(ROD, QE0, F1s)
if nargin < 4 || isempty(n)
  n = 10;
end



%% Solve thing

%%% Initialize ODE options
oopts = odeset();
% Mass matrix
oopts.Mass = 1e-3 * rod.Kee;

% Tracking of initial states
y0seq = zeros(rod.NQe, n + 1);
y0seq(:,1) = qe0;

% Total time of integration
T = 5;
% Timespan of load increase
dt = 1.00;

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
  
  % Update new initial state from current initial state
  y0seq(:,in + 2) = y(end,:);
  
end

% And take last value
qe = y0seq(:,end);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
