function [t, u, udot, uddot] = nwmrk_int(fun, tspan, u0, udot0, uddot0, options)
%% NWMRK_INT



tspan = parsetspan(tspan, options.StepSize);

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

% Loop over all time values
for it = 1:nt
  % Perform a Newmark-Beta step
  [u_out(:,it+1), udot_out(:,it+1), uddot_out(:,it+1), exitflag] = nwmrk_step( ...
      fun ...
    , tspan(it) ...
    , u_out(:,it) ...
    , udot_out(:,it) ...
    , uddot_out(:,it) ...
    , options ...
  );
  
  % Allocate more memory if needed
  if size(u_t, 2) >= it
    u_out     = [ u_out     , zeros(nu, chunk)     ];
    udot_out  = [ udot_out  , zeros(nudot, chunk)  ];
    uddot_out = [ uddot_out , zeros(nuddot, chunk) ];
    
  end
  
end

% Take only the values calculated in the time loop and not all allocated ones
u     = permute(u_out(:,1:it), [2, 1]);
udot  = permute(udot_out(:,1:it), [2, 1]);
uddot = permute(uddot_out(:,1:it), [2, 1]);
t     = permute(tspan, [2, 1]);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
