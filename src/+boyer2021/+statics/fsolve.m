function varargout = fsolve(rod, g0, qe0, F1 ,varargin)
%% FSOLVE 
%
% QE = FSOLVE(ROD)
%
% QE = FSOLVE(ROD, G0)
%
% QE = FSOLVE(ROD, G0, QE0)
%
% QE = FSOLVE(ROD, G0, QE0, F1)
%
% QE = FSOLVE(___, Name, Value)
%
% [QE, FVAL, EXITFLAG, OUTPUT, JACOBIAN] = FSOLVE(___)s
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   G0                  Description of argument G0
%
%   QE0                 Description of argument QE0
%
%   F1                  Description of argument F1
%
% Outputs:
%
%   QE                  Description of argument QE
%
%   FVAL                Description of argument FVAL
%
%   EXITFLAG            Description of argument EXITFLAG
%
%   OUTPUT              Description of argument OUTPUT
%
%   JACOBIAN            Description of argument JACOBIAN
%
% See also:
%   FSOLVE BOYER2021.STATICS.FSOLVE_RESIDUAL BOYER2021.STATICS.ODE



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2021-12-17
% Changelog:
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
% FSOLVE(ROD, G0)
% FSOLVE(ROD, G0, QE0)
% FSOLVE(ROD, G0, QE0, F1)
% FSOLVE(___, Name, Value)
narginchk(1, Inf);

% FSOLVE(___)
% QE = FSOLVE(___)
% [QE, FVAL] = FSOLVE(___)
% [QE, FVAL, EXITFLAG] = FSOLVE(___)
% [QE, FVAL, EXITFLAG, OUTPUT] = FSOLVE(___)
% [QE, FVAL, EXITFLAG, OUTPUT, JACOBIAN] = FSOLVE(___)
nargoutchk(0, 5);

% FSOLVE(ROD)
if nargin < 2 || isempty(g0)
  g0 = boyer2021.cart2tform();
end

% FSOLVE(ROD, G0)
if nargin < 3 || isempty(qe0)
  qe0 = 1e-6 * ( rand(rod.NQe, 1) - 0.5 );
  
end

% FSOLVE(ROD, G0, QE0)
if nargin < 4 || isempty(F1)
  F1 = [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0];
end



%% Build and solve optimization problem

% Options for optimization solver
fopts = optimoptions('fsolve');
fopts.Algorithm = 'levenberg-marquardt';
fopts.Display = 'iter-detailed';
fopts.FunctionTolerance = 1e-12;
fopts.OptimalityTolerance = 1e-12;
fopts.PlotFcn = { @optimplotfval , @optimplotx , @optimplotstepsize };
fopts.StepTolerance = 1e-12;
fopts.UseParallel = true;

% Find generalized strains for load case
[varargout{1:max(1, nargout)}] = fsolve( ...
    @(qek) boyer2021.statics.fsolve_residual(rod, g0, qek, F1) ...
  , qe0 ...
  , optimoptions(fopts, varargin{:}) ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
