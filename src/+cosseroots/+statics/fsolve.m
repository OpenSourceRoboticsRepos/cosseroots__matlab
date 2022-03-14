function varargout = fsolve(rod, t, g0, qe0, F1, options)
%% FSOLVE 
%
% QE = FSOLVE(ROD)
%
% QE = FSOLVE(ROD, T)
%
% QE = FSOLVE(ROD, T, G0)
%
% QE = FSOLVE(ROD, T, G0, F1)
%
% QE = FSOLVE(ROD, T, G0, F1, QE0)
%
% QE = FSOLVE(ROD, T, G0, F1, QE0, OPTIONS)
%
% [QE, FVAL, EXITFLAG, OUTPUT, JACOBIAN] = FSOLVE(___)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to solve the statics.
%
%   G0                      7x1 homogeneous transformations of configuration of
%                           proximal cross section.
%
%   QE0                     Ex1 vector of initial guess of elastic positions.
%
%   F1                      6x1 vector of distal force in world frame.
%
%   OPTIONS                 Options structure with configuration options of the
%                           algorithm.
%
% Outputs:
%
%   QE                      Ex1 vector of elastic positions.
%
%   FVAL                    Value of the objective function at the solution QE.
%
%   EXITFLAG                A flag that describes the exit condition of FSOLVE.
%
%   OUTPUT                  Structure with information about the optimization
%                           process.
%
%   JACOBIAN                Jacobian of objective function at the solution QE.
%
% See also:
%   COSSEROOTS.STATICS.ODE COSSEROOTS.ODE.STATICS.RHS FSOLVE



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-14
% Changelog:
%   2022-03-14
%       * Add argument `T`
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
%   2022-02-02
%       * Replace `VARARGIN` by `OPTIONS` argument
%       * Move `FSOLVE` options into a standalone structure
%       * Fix H1 documentation
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%       * Replace `BOYER2021.CART2TFORM` by `CART2TFORM`
%   2022-01-24
%       * Replace `FSOLVE_RESIDUAL` by `ODE.STATICS.RHS` as it is the same code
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
%       * Unify arguments with `BOYER2021.STATICS.ODE`
%   2021-11-18
%       * Set `UseParallel` of `fsolve` options to `true`
%       * Increase `FunctionTolerance` of `fsolve` to `1e-12`
%   2021-10-20
%       * Initial release



%% Parse arguments

% FSOLVE(ROD)
% FSOLVE(ROD, T)
% FSOLVE(ROD, T, G0)
% FSOLVE(ROD, T, G0, F1)
% FSOLVE(ROD, T, G0, F1, QE0)
% FSOLVE(ROD, T, G0, F1, QE0, OPTIONS)
narginchk(1, 6);

% FSOLVE(___)
% QE = FSOLVE(___)
% [QE, FVAL] = FSOLVE(___)
% [QE, FVAL, EXITFLAG] = FSOLVE(___)
% [QE, FVAL, EXITFLAG, OUTPUT] = FSOLVE(___)
% [QE, FVAL, EXITFLAG, OUTPUT, JACOBIAN] = FSOLVE(___)
nargoutchk(0, 5);

% FSOLVE(ROD)
if nargin < 2 || isempty(t)
  t = 0;
end

% FSOLVE(ROD, T)
if nargin < 3 || isempty(g0)
  g0 = tformunit();
end

% FSOLVE(ROD, T, G0)
if nargin < 4 || isempty(F1)
  F1 = [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ];
end

% FSOLVE(ROD, T, G0, QE0)
if nargin < 5 || isempty(qe0)
  qe0 = 1e-6 * ( rand(rod.NQe, 1) - 0.5 );
end

% FSOLVE(ROD, T, G0, QE0, F1)
if nargin < 6 || isempty(options)
  options = struct();
end



%% Build and solve optimization problem

% Default options
defaultopt = struct( ...
    'Algorithm',            'levenberg-marquardt' ...
  , 'Display',              'iter' ...
  , 'FunctionTolerance',    1e-9 ...
  , 'OptimalityTolerance',  1e-6 ...
  , 'StepTolerance',        1e-9 ...
  , 'UseParallel',          true ...
);

% Get combined options
options = mergestructs(defaultopt, options);
options = reshape(transpose([ fieldnames(options) , struct2cell(options) ]), 1, []);

% Split proximal configuration into quaternion and position
Q0 = tform2quat(g0);
r0 = tform2trans(g0);

% Find generalized strains for load case
[varargout{1:nargout}] = fsolve( ...
    @(qek) cosseroots.ode.statics.rhs(rod, t, Q0, r0, qek, F1) ...
  , qe0 ...
  , optimoptions('fsolve', options{:}) ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
