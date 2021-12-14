function varargout = fsolve(rod, qe0, F1 ,varargin)
%% FSOLVE 
%
% FSOLVE(ROD)
%
% FSOLVE(ROD, Q0)
%
% FSOLVE(ROD, Q0, F1)
%
% FSOLVE(___, Name, Value)
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   Q0                  Description of argument Q0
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
%   BOYER2021.STATICS.FSOLVE_RESIDUAL BOYER2021.STATICS.ODE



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
%       * Unify arguments with `BOYER2021.STATICS.ODE`
%   2021-11-18
%       * Set `UseParallel` of `fsolve` options to `true`
%       * Increase `FunctionTolerance` of `fsolve` to `1e-12`
%   2021-10-20
%       * Initial release



%% Parse arguments

% FSOLVE(ROD)
% FSOLVE(ROD, Q0)
% FSOLVE(ROD, Q0, F1)
% FSOLVE(___, Name, Value)
narginchk(1, Inf);
% FSOLVE(___)
% QE = FSOLVE(___)
% [QE, FVAL] = FSOLVE(___)
% [QE, FVAL, EXITFLAG] = FSOLVE(___)
% [QE, FVAL, EXITFLAG, OUTPUT] = FSOLVE(___)
% [QE, FVAL, EXITFLAG, OUTPUT, JACOBIAN] = FSOLVE(___)
nargoutchk(0, 5);

% Default initial guess
if nargin < 1 || isempty(qe0)
  qe0 = 1e-6 * ( rand(rod.NQe, 1) - 0.5 );
  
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
[varargout{1:nargout}] = fsolve( ...
    @(qek) boyer2021.statics.fsolve_residual(rod, qek, F1) ...
  , qe0 ...
  , optimoptions(fopts, varargin{:}) ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
