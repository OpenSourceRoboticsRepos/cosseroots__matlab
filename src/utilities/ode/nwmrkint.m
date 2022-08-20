function [t, u, udot, uddot, output] = nwmrkint(fun, tspan, u0, udot0, uddot0, options)
%% NWMRKINT Newmark-Beta integrator
%
% [T, U, UDOT, UDDOT] = NWMRKINT(FUN, TSPAN, U0, UDOT0, UDDOT0) perform
% Newmark-Beta time integration of ODE function FUN over time vector TSPAN with
% initial positions U0, velocities UDOT0, and accelerations UDDOT0.
%
% [T, U, UDOT, UDDOT, OUTPUT] = NWMRKINT(___) also returns an output structure
% with additional information on the integration loop such as number of
% iterations per time-step to find next accelerations.
%
% NWMRKINT(___, OPTIONS) sets additional options of Newmark-Beta integrator
% scheme.
%
% Inputs:
%
%   FUN                     Function handle of the ODE to integrate. Its
%                           declaration must either be
%                             FUN(T, U, UDOT, UDDOT)
%                             FUN(T, U, UDOT, UDDOT, INCK)
%                           depending on the use case where
%                             T       current time T_{K},
%                             U       corrected positions at T_{K+1},
%                             UDOT    next corrected velocities at T_{K+1},
%                             UDDOT   next corrected accelerations at T_{K+1},
%                             INCK    current Newton-Loop increment.
% 
%   TSPAN                   1x2 vector of [T0 , TF] or 1xN vector of time stamps
%                           used for time integration.
% 
%   U0                      1xP vector of initial positions.
% 
%   UDOT0                   1xV vector of initial velocities.
% 
%   UDDOT0                  1xA vector of initial accelerations.
% 
%   OPTIONS                 Options structure of parametrization of Newmark-Beta
%                         	integrator.
%
% Outputs:
%
%   T                       1xN array of time stamps at which ODE solution was
%                           obtained.
% 
%   U                       NxP array of solution's positions.
% 
%   UDOT                    NxV array of solution's velocities.
% 
%   UDDOT                   NxA array of solution's accelerations.
%
%   OUTPUT                  Structure with additional solver output information
%                           with fields:
%                             exitflag      flag providing information about the
%                                           convergence of the underlying
%                                           root-finding algorithm
%                             fval          value of dynamics equilibrium at
%                                           last Newton-step.
%                             iterations    number of iterations needed to
%                                           obtain a dynamics-equilibrium
%                                           satisfying ODE function FUN.
%                             stepsize      final step size of the last
%                                           iteration of each time-step loop.
%
% See also:
%   NWMRKSET NWMRKDEFAULTS NWMRKSTEP



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-20
% Changelog:
%   2022-08-20
%       * Replace `NWMRKSET` by `OPTSSET`
%       * Replace `ODEGET` by `OPTSGET`
%   2022-08-12
%       * Add tic/toc support for each time step
%   2022-08-11
%       * Add support for ODE functions not requiring the Newmark-Beta increment
%       but simply using FUN(T, U, UDOT, UDDOT) as definition
%   2022-07-28
%       * Update H1 documentation on the format of FUN
%   2022-04-11
%       * Increase temporal chunk size to 100
%   2022-03-01
%       * Update H1 documentation
%   2022-02-28
%       * Add `OUTPUT` output argument
%       * Fix not setting initial value before going into integration loop
%       * Unify function names of Newmark-Beta integrator pack
%   2022-02-24
%       * Initial release



%% Parse arguments

% NWMRKINT(FUN, TSPAN, U0, UDOT0, UDDOT0)
% NWMRKINT(FUN, TSPAN, U0, UDOT0, UDDOT0, OPTIONS)
narginchk(5, 6);

% [T, U, UDOT, UDDOT] = NWMRKINT(___)
% [T, U, UDOT, UDDOT, OUTPUT] = NWMRKINT(___)
nargoutchk(4, 5);

% NWMRKINT(FUN, TSPAN, U0, UDOT0, UDDOT0)
if nargin < 6 || isempty(options)
  options = struct();
end



%% Algorithm

% Update options structure with sane defaults
options = optsset(nwmrkdefaults(), options);

% Make sure tspan is of the correct form
tspan = parsetspan(tspan, optsget(options, 'StepSize', 1e-3, 'fast'));
nt = numel(tspan);

% Counting variables
nu     = numel(u0);
nudot  = numel(udot0);
nuddot = numel(uddot0);

% Chunk size of pre-allocated memory
chunk = 100;

% Initialize loop variables
u_out     = zeros(nu, chunk);
udot_out  = zeros(nudot, chunk);
uddot_out = zeros(nuddot, chunk);

% Set initial values on solutions vectors
u_out(:,1)     = u0;
udot_out(:,1)  = udot0;
uddot_out(:,1) = uddot0;

% Initialize output structure
output = struct( ...
    'algorithm',  [] ...
  , 'exitflag',   [] ...
  , 'fval',       [] ...
  , 'iterations', [] ...
  , 'jacobian',   [] ...
  , 'stepsize',   [] ...
  , 'telapsed',   [] ...
);
output_out = repmat(output, 1, chunk);

% Output counter
nout = 2;

% Prepare function callback to take the right number of inputs
funfcn = prepare_odefun(fun);

% Loop over all time values
for it = 1:nt
  % Perform a Newmark-Beta step
  [u_out(:,it+1), udot_out(:,it+1), uddot_out(:,it+1), output_out(it)] = nwmrkstep( ...
      funfcn ...
    , tspan(it) ...
    , u_out(:,it) ...
    , udot_out(:,it) ...
    , uddot_out(:,it) ...
    , options ...
  );
  
  % Increase output index counter
  nout = nout + 1;
  
  % Allocate more memory if needed
  if nout >= size(u_out, 2)
    u_out      = [ u_out      , zeros(nu, chunk)     ];
    udot_out   = [ udot_out   , zeros(nudot, chunk)  ];
    uddot_out  = [ uddot_out  , zeros(nuddot, chunk) ];
    output_out = [ output_out , repmat(output, 1, chunk) ];
    
  end
  
end

% Take only the values calculated in the time loop and not all allocated ones
u      = permute(u_out(:,1:it), [2, 1]);
udot   = permute(udot_out(:,1:it), [2, 1]);
uddot  = permute(uddot_out(:,1:it), [2, 1]);
t      = permute(tspan, [2, 1]);
output = output_out(1:it);


end


function funfcn = prepare_odefun(fun)
%% PREPARE_ODEFUN Prepare ODE function to take the right amount of inputs
%
% FUNFCN = PREPARE_ODEFUN(FUN)
%
% Inputs:
%
%   FUN                     Function handle for Newmark-Beta integrator of
%                           different input counts.
%
% Outputs:
%
%   FUNFCN                  NWMRKINT-compatible function handle of form
%                             F(T, U, UDOT, UDDOT, INCK)



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-11
% Changelog:
%   2022-08-11
%       * Initial release



%% Parse arguments

% PREPARE_ODEFUN(FUN)
narginchk(1, 1);

% PREPARE_ODEFUN(___)
% FUNFCN = PREPARE_ODEFUN(___)
nargoutchk(0, 1);



%% Prepare function callback

switch nargin(fun)
  % FUN(T, U, UDOT, UDDOT)
  case 4
    % Wrap another function around it
    funfcn = @(t, u, udot, uddot, ~) fun(t, u, udot, uddot);
    
  % FUN(T, U, UDOT, UDDOT, INCK)
  case 5
    % Just copy the function callback
    funfcn = fun;
    
  otherwise
    throwAsCaller(MException('COSSEROOTS:NWMRKINT:IncorrectNargin', 'Incorrect number of input arguments to ODE-function. Expected 4 or 5, but received %d.', nargin(fun)));
    
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
