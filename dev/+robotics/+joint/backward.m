function y = backward(joint, t, xkc, xj, Fkc)
%% BACKWARD
%
% Y = BACKWARD(JOINT, T, XK, XJ, FJ)
%
% Inputs:
%
%   JOINT                   Joint object.
% 
%   T                       Scalar time
%
%   XKC                     Kinematic state structure with fields
%                             g       7x1
%                             eta     6x1
%                             etadot  6x1
%                           of the joint's succeeding body.
%
%   XJ                      Joint state structure with fields
%                             q       Qx1
%                             qd      Qx1
%                             qddot   Qx1
%                           of joint JOINT's state.
%
%   FKC                     6x1 vector of forces on joint's succeeding body.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-01
% Changelog:
%   2022-08-01
%       * Initial release



%% Parse arguments

% BACKWARD(JOINT, T, XK, XJ, FK)
narginchk(5, 5);
% BACKWARD(___)
% Y = BACKWARD(___)
nargoutchk(0, 1);



%% Algorithm

% Get model information of joint
[g, S] = robotics.joint.model(joint, xj);

% Build state vector of this transformation
y = [ ...
  ... % Force transported through joint
  transpose(adginv(g)) * Fkc ; ...
  ... % Joint forces
  transpose(S) * Fkc ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
