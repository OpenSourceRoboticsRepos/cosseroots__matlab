function [res, jac] = nwmrkresidual(mdl, t, u, udot, uddot, incu, options)
%% NWMRKRESIDUAL Calculate the Newmark-Beta residual for a given system
%
% Inputs:
%
%   MDL                     Model object.
% 
%   T                       Scalar time constant.
% 
%   U                       Model state structure with fields
%                             u       Px1
%                             udot    Vx1
%                             uddot   Ax1
% 
%   FEXT                    1xB structure array of external forces on bodies
%                           with fields
%                             f   6x1
%                             qa  Qx1
%
%   VU                      Newmark-Beta state variation structure with fields
%                             vu      Ax1
%
% Outputs:
%
%   RES                     Dynamics residual of the system i.e., the result of
%                             f - idm(mdl, t, u, fext)
% 
%   JAC                     Jacobian of the dynamics residual



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-08
% Changelog:
%   2022-08-08
%       * Initial release



%% Parse arguments

% NWMRKRESIDUAL(MDL, T, U, UDOT, UDDOT, INCU, OPTIONS)
narginchk(7, 7);

% NWMRKRESIDUAL(___)
% RES = NWMRKRESIDUAL(___)
% [RES, JAC] = NWMRKRESIDUAL(___)
nargoutchk(0, 2);



%% Algorithm

% Joint state
q = mambo.model.u2q(mdl, t, u, udot, uddot);

% Forward iteration to get body kinematics to calculate joint variations
xb = mambo.kinematics.forward(mdl, t, q, options);

% Variation of joints
vq = mambo.model.vu2vq(mdl, t, xb, incu, options);

% No additional external forces
fext = zeros(6, mdl.NBodies);

% [RES, JAC] = NWMRKRESIDUAL(___)
if nargout > 1
  [res, jac] = mambo.dynamics.tidm(mdl, t, q, fext, vq, options);

% NWMRKRESIDUAL(___)
% RES = NWMRKRESIDUAL(___)
else
  res = mambo.dynamics.idm(mdl, t, q, fext, options);
  
end

% Remove rows representing the base acceleration in case of a fixed based model
if mdl.FixedBase
  res(1:6) = [];
  jac(1:6,:) = [];
  
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
