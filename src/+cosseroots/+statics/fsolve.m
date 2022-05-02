function varargout = fsolve(rod, F1, qe0, xk, t, options)%#codegen
% fsolve(rod, F1, qe0, xk, t, options)
%% FSOLVE 
%
% QE = FSOLVE(ROD, F1, QE0)
%
% QE = FSOLVE(ROD, F1, QE0, XK)
%
% QE = FSOLVE(ROD, F1, QE0, XK, T)
%
% QE = FSOLVE(ROD, F1, QE0, XK, T, OPTIONS)
%
% [QE, FVAL, EXITFLAG, OUTPUT, JACOBIAN] = FSOLVE(___)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   F1                      6x1 vector of distal force in world frame.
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
% Date: 2022-05-02
% Changelog:
%   2022-05-02
%       * Update function signature to accept new COSSEROOTS.STATE structures
%       make function interface cleaner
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

% FSOLVE(ROD, F1, QE0)
% FSOLVE(ROD, F1, QE0, XK)
% FSOLVE(ROD, F1, QE0, XK, T)
% FSOLVE(ROD, F1, QE0, XK, T, OPTIONS)
narginchk(3, 6);

% FSOLVE(___)
% QE = FSOLVE(___)
% [QE, FVAL] = FSOLVE(___)
% [QE, FVAL, EXITFLAG] = FSOLVE(___)
% [QE, FVAL, EXITFLAG, OUTPUT] = FSOLVE(___)
% [QE, FVAL, EXITFLAG, OUTPUT, JACOBIAN] = FSOLVE(___)
nargoutchk(0, 5);

% FSOLVE(ROD, F1, FQ0)
if nargin < 4 || isempty(xk)
  xk = tformunit();
end

% FSOLVE(ROD, F1, FQ0, XK)
if nargin < 5 || isempty(t)
  t = 0.0;
end

% FSOLVE(ROD, F1, FQ0, XK, T)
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

% Parameter structure
p = struct('time', [], 'rod', []);
p.time = t;
p.rod = rod;

% Find generalized strains for load case
[varargout{1:nargout}] = fsolve( ...
    @(qek) cosseroots.ode.statics.rhs(rod, t, xk, cosseroots.state.joint(qek), F1) ...
  , qe0 ...
  , optimoptions('fsolve', options{:}) ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
