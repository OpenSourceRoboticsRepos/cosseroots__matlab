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
%   FUN                     Function handle of the ODE to integrate. Must take
%                           arguments (T, U, UDOT, UDDOT, INCK, OPTIONS) where
%                           (U, UDOT, UDDOT) are positions, velocities, and
%                           accelerations at next time step T_{K + 1}, and INCK
%                           is the Newmark-Beta increment at the current
%                           Newton-Raphson loop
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
%                           exitflag:   flag providing information about the
%                                       underlying Newton-Raphson loop.
%                           fval:       value of dynamics equilibrium at last
%                                       Newton-step.
%                           iterations: number of iterations needed to obtain a
%                                       dynamics-equilibrium satisfying
%                                       acceleration UDDOT.
%                           stepsize:   final step size of the last iteration of
%                                       each time-step loop.
%
% See also:
%   NWMRKSET NWMRKDEFAULTS



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-07-28
% Changelog:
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
options = nwmrkset(nwmrkdefaults(), options);

% Make sure tspan is of the correct form
tspan = parsetspan(tspan, odeget(options, 'StepSize', 1e-3, 'fast'));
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
);
output_out = repmat(output, 1, chunk);

% Output counter
nout = 2;

% Loop over all time values
for it = 1:nt
  % Perform a Newmark-Beta step
  [u_out(:,it+1), udot_out(:,it+1), uddot_out(:,it+1), output_out(it)] = nwmrkstep( ...
      fun ...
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


function tspan = parsetspan(tspan, h)
%% PARSETSPAN Parse a time span vector
%
% TSPAN = PARSETSPAN(TSPAN, H)
%
% Inputs:
%
%   TSPAN                   1xN array of timestamps or 1x2 array of [ T0 , TF ]
%                           to parse with step size H.
%
%   H                       Step size used to convert a 1x2 array TSPAN into a
%                           1xN array of timestamps.
%
% Outputs:
% 
%   TSPAN                   1xN array of timestamps where adjacent timestamps
%                           are a time step size of H apart.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-24
% Changelog:
%   2022-02-24
%       * Initial release



%% Parse arguments

% PARSETSPAN(TSPAN, H)
narginchk(2, 2);

% PARSETSPAN(___)
% TSPAN = PARSETSPAN(___)
nargoutchk(0, 1)



%% Algorithm

if numel(tspan) == 2
  tspan = timespace(tspan(1), tspan(2), h);
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
