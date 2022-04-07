function [un, udotn, uddotn] = nwmrkcorrect(up, udotp, uddotp, inck, options)%#codegen
%% NWMRKCORRECT Newmark-Beta corrector for a single Rod
%
% [UN, UDOTN, UDDOTN] = NWMRKCORRECT(UP, UDOTP, UDDOTP, INCK) corrects next
% generalized positions UN, generalized velocities UDOTN, and generalized
% accelerations UDDOTN based on current prediected generalized positions UP,
% generalized velocities UDOTP, and generalized accelerations UDDOTP.
%
% NWMRKCORRECT(___, OPTIONS) uses non-default options structure OPTIONS for
% parametrization of Newmark-Beta scheme.
%
% Inputs:
%
%   UP                      (7+E)x1 array of predicted generalized positions.
% 
%   UDOTP                   (6+E)x1 array of predicted generalized velocities.
% 
%   UDDOTP                  (6+E)x1 array of predicted generalized
%                           accelerations.
%
%   INCK                    (6+E)x1 array of Newmark beta update step.
% 
%   OPTIONS                 Structure of parameters for Newmark-Beta
%                           intergrator.
%
% Outputs:
%
%   UN                      (7+E)x1 array of corrected generalized positions.
% 
%   UDOTN                   (6+E)x1 array of corrected generalized velocities.
% 
%   UDDOTN                  (6+E)x1 array of corrected generalized
%                           accelerations.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-04-07
% Changelog:
%   2022-04-07
%     * Rename argument `INCN` to `INCK` indicating the increment at the `K`-th
%     step
%     * Rename argument `DU` to `INCN`
%     * Remove scaling of `DU` as it is now handled by the outer `NWMRKSTEP`
%     loop depending on the solver parametrization
%   2022-03-04
%       * Fix calculation ot Newmark correction by changing from updates on the
%       acceleration level to updates on the position level
%   2022-03-02
%       * Initial release



%% Parse arguments

% NWMRKCORRECT(U, UDOT, UDDOT, INCK, OPTIONS)
narginchk(5, 5);

% [UP, UDOTP, UDDOTP] = NWMRKCORRECT(___)
nargoutchk(3, 3);



%% Algorithm

% Extract parametrization of Newmark-Beta scheme from options structure
b = odeget(options, 'Beta',     1 / 6,    'fast');
g = odeget(options, 'Gamma',    1 / 2,    'fast');
h = odeget(options, 'StepSize', 5 * 1e-3, 'fast');
h2 = h * h;

% Change INCK from acceleration level to position level
inck = inck / b / h2;

% Split solutions into rigid and elastic solutions
[un_r,     un_e]     = unbundle(up, 7, -1);
[udotn_r,  udotn_e]  = unbundle(udotp, 6, -1);
[uddotn_r, uddotn_e] = unbundle(uddotp, 6, -1);
[incu_r,   incu_e]   = unbundle(inck, 6, -1);

% Correct rigid solutions using SO3
[un_r, udotn_r, uddotn_r] = nwmrkcorrect_so3r3(un_r, udotn_r, uddotn_r, incu_r, options);
% And correct elastic solutions using standard vector space prediction
[un_e, udotn_e, uddotn_e] = nwmrkcorrect(un_e, udotn_e, uddotn_e, incu_e, options);

% Re-combine solutions4
un     = [ un_r ;     un_e ];
udotn  = [ udotn_r ;  udotn_e ];
uddotn = [ uddotn_r ; uddotn_e ];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
