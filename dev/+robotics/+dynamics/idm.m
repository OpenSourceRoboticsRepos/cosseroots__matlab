function F = idm(body, xk)
%% IDM Inverse dynamics model of a rigid body
%
% F = IDM(BODY, XK)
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
% Outputs:
%
%   F                       6x1 vector of forces needed to achieve this motion.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-01
% Changelog:
%   2022-08-01
%       * Initial release



%% Parse arguments

% IDM(BODY, XK)
narginchk(2, 2);

% IDM(___)
% F = IDM(___)
nargoutchk(0, 1);



%% Algorithm

% Quick access to some often used variables
eta = xk.eta;
M   = body.MassMatrix;

% Total force acting on the system
F = M * xk.etadot + ...
  - transpose(ady(eta)) * M * eta + ...
  - transpose(adg(quat2tform(tform2quat(xk.g)))) * ( M * gravity(body) );


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
