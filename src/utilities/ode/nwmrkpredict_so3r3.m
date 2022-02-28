function [pu, pdu] = nwmrkpredict_so3r3(u, du, ddu, options)
%% NWMRKPREDICT_SO3R3 Prediction step of Newmark-Beta integrator scheme
%
% [PNU, PNDU] = NWMRKPREDICT_SO3R3(U, DU, DDU) predicts next generalized positions PNU
% and generalized velocities PNDU based on current generalized positions U,
% generalized velocities DU, and generalized accelerations DDU.
%
% NWMRKPREDICT_SO3R3(___, OPTIONS) uses non-default options structure OPTIONS for
% parametrization of Newmark-Beta scheme.
%
% Inputs:
%
%   U                       Nx1 array of current generalized positions.
% 
%   DU                      Nx1 array of current generalized velocities.
% 
%   DDU                     Nx1 array of current generalized accelerations.
% 
%   OPTIONS                 Structure of parameters for Newmark-Beta
%                           intergrator.
%
% Outputs:
%
%   PNU                     Nx1 array of predicted generalized positions.
% 
%   PNDU                    Nx1 array of predicted generalized velocities.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-28
% Changelog:
%   2022-02-28
%       * Unify function names of Newmark-Beta integrator pack
%   2022-02-20
%       * Initial release



%% Parse arguments

% NWMRKPREDICT_SO3R3(U, DU, DDU)
% NWMRKPREDICT_SO3R3(U, DU, DDU, OPTIONS)
narginchk(3, 4);

% [PU, PDU] = NWMRKPREDICT_SO3R3(___)
nargoutchk(2, 2);

% NWMRKPREDICT_SO3R3(U, DU, DDU)
if nargin < 4 || isempty(options)
  options = struct();
end



%% Algorithm

% Parse options
options = mergestructs(nwmrkset(), options);

% Predict using the corrector formula with a zero predicted acceleration.
[pu, pdu] = nwmrkcorrect(u, du, ddu, 0 .* ddu, options);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
