function [up, udotp, uddotp] = nwmrkpredict(u, udot, uddot, options)%#codegen
%% NWMRKPREDICT Newmark-Beta predictor for a single Rod
%
% [UP, UDOTP, UDDOTP] = NWMRKPREDICT(U, UDOT, UDDOT) predicts next generalized
% positions UP, generalized velocities UDOTP, and generalized accelerations
% UDDOTP based on current generalized positions U, generalized velocities UDOT,
% and generalized accelerations UDDOT.
%
% NWMRKPREDICT(___, OPTIONS) uses non-default options structure OPTIONS for
% parametrization of Newmark-Beta scheme.
%
% Inputs:
%
%   U                       (7+E)x1 array of current generalized positions.
% 
%   UDOT                    (6+E)x1 array of current generalized velocities.
% 
%   UDDOT                   (6+E)x1 array of current generalized accelerations.
% 
%   OPTIONS                 Structure of parameters for Newmark-Beta
%                           intergrator.
%
% Outputs:
%
%   UP                      (7+E)x1 array of predicted generalized positions.
% 
%   UDOTP                   (6+E)x1 array of predicted generalized velocities.
% 
%   UDDOTP                  (6+E)x1 array of predicted generalized
%                           accelerations.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-02
% Changelog:
%   2022-03-02
%       * Initial release



%% Parse arguments

% NWMRKPREDICT(U, UDOT, UDDOT, OPTIONS)
narginchk(4, 4);

% [UP, UDOTP, UDDOTP] = NWMRKPREDICT(___)
nargoutchk(3, 3);



%% Algorithm

% Split solutions into rigid and elastic solutions
[u_r,     u_e]     = unbundle(u, 7, -1);
[udot_r,  udot_e]  = unbundle(udot, 6, -1);
[uddot_r, uddot_e] = unbundle(uddot, 6, -1);

% Predict rigid solutions using SO3
[up_r, udotp_r, uddotp_r] = nwmrkpredict_so3r3(tpar2tform(u_r), udot_r, uddot_r, options);
% And predict elastic solutions using standard vector space prediction
[up_e, udotp_e, uddotp_e] = nwmrkpredict(u_e, udot_e, uddot_e, options);

% Re-combine solutions
up     = [ tform2tpar(up_r) ;     up_e ];
udotp  = [ udotp_r ;  udotp_e ];
uddotp = [ uddotp_r ; uddotp_e ];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
