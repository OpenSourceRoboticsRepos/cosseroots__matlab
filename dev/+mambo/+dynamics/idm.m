function F0Qa = idm(mdl, t, q, fext, options)
%% IDM Inverse dynamics model of the whole system
%
% IDM(MDL, T, Q, FEXT)
%
% IDM(MDL, T, Q, FEXT, OPTIONS)
%
% Inputs:
%
%   MDL                     System object.
% 
%   T                       Scalar time at which to evaluate the IDM.
%
%   Q                       Joint state structure with fields
%                             q       Qx1
%                             qdot    Qx1
%                             qddot   Qx1
% 
%   FEXT                    1x4 structure array of efforts with fields
%                             f       6x1
%                             qa      QJx1
%
%   OPTIONS                 Options structure to parametrize some lower-level
%                           algorithms.
%
% Outputs:
%
%   F0                      6x1 vector of proximal forces on body 0 (left
%                           drone).



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-01
% Changelog:
%   2022-08-01
%       * Initial release



%% Parse arguments

% IDM(MDL, T, Q, FEXT)
% IDM(MDL, T, Q, FEXT, OPTIONS)
narginchk(4, 5);

% F0 = IDM(___)
nargoutchk(0, 1);

% IDM(MDL, T, Q, FEXT)
if nargin < 5 || isempty(options)
  options = struct();
end



%% Algorithm

% Forward projection
x   =   mambo.kinematics.forward(mdl, t, q, options);

% Backward projection
F0Qa = mambo.kinematics.backward(mdl, t, x, q, fext, options);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
