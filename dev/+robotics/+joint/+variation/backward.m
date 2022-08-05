function vF0Qa = backward(joint, t, xc, qj, Fj, vxc, vqj, vFj)
%% BACKWARD
%
% VF0QA = BACKWARD(JOINT, T, XC, QJ, FJ, VXC, VQJ, VFJ)
%
% Inputs:
%
%   JOINT                   Joint object.
% 
%   T                       Scalar time
%
%   XC                      Kinematic state structure with fields
%                             g       7x1
%                             eta     6x1
%                             etadot  6x1
%                           of the joint's attached body.
%
%   QJ                      Joint state structure of joint JOINT with fields
%                             q       Qx1
%                             qd      Qx1
%                             qddot   Qx1
%
%   FJ                      6x1 vector of forces on joint's succeeding body.
%
%   VXC                     Kinematic variation state structure of body with
%                           fields
%                             zeta    6xV
%                             eta     6xV
%                             etadot  6xV
%
%   VQJ                     Kinematic variation state structure of joint with
%                           fields
%                             q       QxV
%                             qdot    QxV
%                             qddot   QxV
%
%   VFJ                     6xV array of variation of forces on joint.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-01
% Changelog:
%   2022-08-01
%       * Initial release



%% Parse arguments

% BACKWARD(JOINT, T, XC, QJ, FJ, VXC, VQJ, VFJ)
narginchk(8, 8);
% BACKWARD(___)
% VF0QA = BACKWARD(___)
nargoutchk(0, 1);



%% Algorithm 

% Get model information of joint
[g, S] = robotics.joint.model(joint, qj);

% Variation of geometric transformation
vzeta = S * vqj.q;

% Variation of force transmitted by joint
vF0 = transpose(adginv(g)) * vFj + ...
    - adaty(transpose(adginv(g)) * Fj) * vzeta;

% Variation of internal actuation of joint
vQa = transpose(S) * vFj;



%% Make Output

% Build state vector of this transformation
vF0Qa = [ ...
  vF0 ; ...
  vQa ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
