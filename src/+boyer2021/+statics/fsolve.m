function [q, fval, exitflag, output, jacobian] = fsolve(rod, F1, q0, varargin)
%% FSOLVE 
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   Q0                  Description of argument Q0
%
% Outputs:
%
%   Q                   Description of argument Q
%
%   FVAL                Description of argument FVAL
%
%   EXITFLAG            Description of argument EXITFLAG
%
%   OUTPUT              Description of argument OUTPUT
%
%   JACOBIAN            Description of argument JACOBIAN



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2021-11-18
% Changelog:
%   2021-11-18
%       * Set `UseParallel` of `fsolve` options to `true`
%       * Increase `FunctionTolerance` of `fsolve` to `1e-12`
%   2021-10-20
%       * Initial release



%% Parse arguments

% FSOLVE(ROD)
% FSOLVE(ROD, Q0)
% FSOLVE(___, Name, Value)
narginchk(1, Inf);
% FSOLVE(___)
% Q = FSOLVE(___)
% [Q, FVAL] = FSOLVE(___)
% [Q, FVAL, EXITFLAG] = FSOLVE(___)
% [Q, FVAL, EXITFLAG, OUTPUT] = FSOLVE(___)
% [Q, FVAL, EXITFLAG, OUTPUT, JACOBIAN] = FSOLVE(___)
nargoutchk(0, 5);

% Default initial guess
if nargin < 2 || isempty(q0)
  q0 = 1e-6 * ( rand(nrod.NQ, 1) - 0.5 );
  
end



%% Build and solve optimization problem

% Options for optimization solver
fopts = optimoptions('fsolve');
fopts.Algorithm = 'levenberg-marquardt';
fopts.Display = 'iter-detailed';
fopts.FunctionTolerance = 1e-12;
fopts.OptimalityTolerance = 1e-12;
fopts.PlotFcn = {@optimplotx, @optimplotfval, @optimplotstepsize};
fopts.StepTolerance = 1e-12;
fopts.UseParallel = true;

% Find generalized strains for load case
q = fsolve( ...
    @(qe) boyer2021.statics.fsolve_residual(rod, F1, qe) ...
  , q0 ...
  , optimoptions(fopts, varargin{:}) ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
