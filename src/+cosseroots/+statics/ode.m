function qe = ode(rod, g0, qe0, F1, n, varargin)%#codegen
%% ODE 
%
% QE = ODE(ROD)
%
% QE = ODE(ROD, G0)
% 
% QE = ODE(ROD, G0, QE0)
%
% QE = ODE(ROD, G0, QE0, F1)
%
% QE = ODE(ROD, G0, QE0, F1, N)
%
% QE = ODE(___, Name, Value)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   G0                      7x1 homogeneous transformations of configuration of
%                           proximal cross section.
%
%   QE0                     Ex1 vector of initial guess of elastic positions.
%
%   F1                      6x1 vector of distal force in world frame.
%
%   N                       Number of steps of increasing external force F1 from
%                           0 (zero) to F1.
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
% Date: 2022-03-11
% Changelog:
%   2022-03-11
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

% ODE(ROD, G0)
% ODE(ROD, G0, QE0)
% ODE(ROD, G0, QE0, F1)
% ODE(ROD, G0, QE0, F1, N)
% ODE(___, Name, Value)
narginchk(2, Inf);

% ODE(___)
% QE = ODE(___)
nargoutchk(0, 1);

% ODE(ROD)
if nargin < 2 || isempty(g0)
  g0 = tformunit();
end

% ODE(ROD, G0)
if nargin < 3 || isempty(qe0)
  qe0 = zeros(rod.NQe, 1);
end

% ODE(ROD, G0, QE0)
if nargin < 4 || isempty(F1)
  F1 = [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ];
end

% ODE(ROD, G0, QE0, F1)
if nargin < 5 || isempty(n)
  n = 10;
end



%% Solve thing

% Initialize ODE options
oopts = odeset();

% Tracking of initial states
y0seq = zeros(rod.NQe, n + 1);
y0seq(:,1) = qe0;

% Split proximal configuration into quaternion and position
Q0 = tform2quat(g0);
r0 = tform2trans(g0);

% Total time of integration for each load case
T = 5;
% Timespan of load increase
dt = 1.00;

% Mass matrix
oopts.Mass = @(t, y) cosseroots.ode.statics.mass(rod, t, y, []);

% Integrate ODE until a static state is achieved
for in = 0:n
  % Get correct initial state
  y0 = y0seq(:,in + 1);
  
  % Integrate damped statics equation
  [t, y] = ode23tb( ...
    @(t_, y_) cosseroots.ode.statics.rhs( ...
        rod ...
      , t_ ...
      , Q0 ...
      , r0 ...
      , y_ ...
      , ( 0 < in ) * ( (in - 1) + lerp(0, dt, t_) ) / n .* F1 ... % scaled force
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
