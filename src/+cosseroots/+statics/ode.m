function qe = ode(rod, F1, qe0, xk, t, n, options, solver)%#codegen
%% ODE 
%
% QE = ODE(ROD, F1, QE0)
%
% QE = ODE(ROD, F1, QE0, XK)
%
% QE = ODE(ROD, F1, QE0, XK, T)
%
% QE = ODE(ROD, F1, QE0, XK, T, N)
%
% QE = ODE(ROD, F1, QE0, XK, T, N, OPTIONS)
%
% QE = ODE(ROD, F1, QE0, XK, T, N, OPTIONS, SOLVER)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   F1                      6x1 vector of distal force in body frame.
%
%   QE0                     Ex1 vector of initial values for statics solver.
%
%   XK                      Kinematic state structure with fields
%                             g       7x1
%                             eta     6x1
%                             etadot  6x1
%
%   T                       Scalar time at which to solve the statics.
%
%   N                       Number of steps in which to devide load increase.
%
%   OPTIONS                 ODE-options structure compatible with ODESET.
%                           Default: struct().
%
%   SOLVER                  ODE-solver for time-integration of quasi-static ODE.
%                           Default: @ode15s.
%
% Outputs:
%
%   QE                      Ex1 vector of elastic positions.
%
% See also:
%   ODE23TB COSSEROOTS.ODE.STATICS.RHS COSSEROOTS.ODE.STATICS.MASS
%   COSSEROOTS.STATICS.FSOLVE



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-05-02
% Changelog:
%   2022-05-02
%       * Update function signature to accept new COSSEROOTS.STATE structures
%       make function interface cleaner
%   2022-03-14
%       * Add argument `T`
%   2022-03-11
%       * Add argument `SOLVER`
%       * Replace `VARARGIN` by `OPTIONS` structure
%       * Update arguments in call of `COSSEROOTS.ODE.STATICS.RHS`
%       * Update H1 documentation
%       * Replace all occurences of `HTP*` with `TFORM*` to stay consistent with
%       MATLAB's robotics toolbox
%   2022-03-01
%       * Update H1 documentation
%   2022-02-14
%       * Replace homogeneous transformation matrices by their parameter vector.
%       This now makes use of `htp*` instead of `tform*` functions
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%       * Replace `BOYER2021.CART2TFORM` by `CART2TFORM`
%   2021-12-21
%       * Update algorithm and improve linear interpolation of external force
%       F1
%   2021-12-17
%       * Add parameter `G0` to know the proximal cross-section's transformation
%       and remove use of property `ROD.G0`
%       * Update H1 documentation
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

% ODE(ROD, F1, QE0)
% ODE(ROD, F1, QE0, XK)
% ODE(ROD, F1, QE0, XK, T)
% ODE(ROD, F1, QE0, XK, T, N)
% ODE(ROD, F1, QE0, XK, T, N, OPTIONS)
% ODE(ROD, F1, QE0, XK, T, N, OPTIONS, SOLVER)
narginchk(1, 8);

% ODE(___)
% QE = ODE(___)
nargoutchk(0, 1);

% ODE(ROD)
if nargin < 2 || isempty(t)
  t = 0;
end

% ODE(ROD, T)
if nargin < 3 || isempty(g0)
  g0 = tformunit();
end

% ODE(ROD, T, G0)
if nargin < 4 || isempty(qe0)
  qe0 = zeros(rod.NQe, 1);
end

% ODE(ROD, T, G0, QE0)
if nargin < 5 || isempty(F1)
  F1 = [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ];
end

% ODE(ROD, T, G0, QE0, F1)
if nargin < 6 || isempty(n)
  n = 10;
end

% ODE(ROD, F1, QE0)
if nargin < 4 || isempty(xk)
  xk = cosseroots.state.kinematics(tformunit());
end

% ODE(ROD, F1, QE0, XK)
if nargin < 5 || isempty(t)
  t = 0.0;
end

% ODE(ROD, F1, QE0, XK, T)
if nargin < 6 || isempty(n)
  n = 10;
end

% ODE(ROD, F1, QE0, XK, T, N)
if nargin < 7 || isempty(options)
  options = struct();
end

% ODE(ROD, F1, QE0, XK, T, N, OPTIONS)
if nargin < 8 || isempty(solver)
  solver = @ode15s;
end



%% Solve thing

% Initialize ODE options
options = odeset(struct(), options);

% Tracking of initial states
y0seq = zeros(rod.NQe, n + 1);
y0seq(:,1) = qe0;

% Total time of integration for each load case
T = 5;
% Timespan of load increase
dt = 1.00;

% Mass matrix
options.Mass = @(t, y) cosseroots.ode.statics.mass(rod, t, xk, cosseroots.state.joint(y), F1);

% Integrate ODE until a static state is achieved
for in = 0:n
  % Get correct initial state
  y0 = y0seq(:,in + 1);
  
  % Integrate damped statics equation
  [~, y] = solver( ...
      @(t_, y_) cosseroots.ode.statics.rhs( ...
        rod ...
      , t ...
      , xk ...
      , cosseroots.state.joint(y_) ...
      , ( 0 < in ) * ( (in - 1) + lerp(0, dt, t_) ) / n .* F1 ... % scaled force
    ) ...
    , [0 , T] ...
    , y0 ...
    , options ...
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
