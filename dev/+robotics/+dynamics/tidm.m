function [F, vF] = tidm(body, xk, xvk)
%% TIDM Tangent of inverse dynamics model of a rigid body
%
% [F, VF] = IDM(BODY, G, ETA, ETADOT)
%
% Inputs:
%
%   BODY                    Rigid body object.
%
%   XK                      Kinematic state structure with fields
%                             g       7x1
%                             eta     6x1
%                             etadot  6x1
%
%   XVK                     Kinematic variation state structure with fields
%                             zeta    6x6
%                             eta     6x6
%                             etadot  6x6
% 
% Outputs:
%
%   F                       6x1 vector of forces needed to achieve this motion.
%
%   VF                      6x6 matrix of variation of F.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-01
% Changelog:
%   2022-08-01
%       * Initial release



%% Parse arguments

% TIDM(BODY, XK, XVK)
narginchk(3, 3);

% TIDM(___)
% F = TIDM(___)
% [F, VF] = TIDM(___)
nargoutchk(0, 2);



%% Algorithm

% Quick access to some often used variables
eta  = xk.eta;
veta = xvk.eta;
M    = body.MassMatrix;

% Gravitational forces in body frame
Fgrav = transpose(adg(quat2tform(tform2quat(xk.g)))) * ( M * gravity(body) );

% Total force acting on the system
F = M * xk.etadot + ...
  - transpose(ady(eta)) * M * eta + ...
  - Fgrav;

% Variation of total forces
vF = pagemult(M, xvk.etadot) + ...
    - pagemult(permute(ady(eta), [2, 1, 3]), pagemult(M, veta)) + ...
    + pagemult(adaty(M * eta), veta) + ...
    + pagemult(adaty(Fgrav), xvk.zeta .* [ 1 ; 1 ; 1 ; 0 ; 0 ; 0 ]) ;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
