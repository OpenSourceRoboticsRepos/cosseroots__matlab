function y = forward(joint, t, xk, xj)
%% FORWARD
%
% Y = FORWARD(JOINT, T, XK, XJ)
%
% Inputs:
%
%   JOINT                   Description of argument JOINT
% 
%   T                       Description of argument T
% 
%   XK                      Description of argument XK
% 
%   XJ                      Description of argument XJ



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-07-29
% Changelog:
%   2022-07-29
%       * Initial release



%% Parse arguments

% FORWARD(JOINT, T, XK, XJ)
narginchk(4, 4);
% FORWARD(___)
% Y = FORWARD(___)
nargoutchk(0, 1);



%% Algorithm

% Depending on the type of joint, we have to calculate different things
switch joint.Code
  case 'Rx'
    g = rotm2tform(rotx(xj.q));
    S = delta(1, 6);
    
  case 'Ry'
    g = rotm2tform(roty(xj.q));
    S = delta(2, 6);
    
  case 'Rz'
    g = rotm2tform(rotz(xj.q));
    S = delta(3, 6);
    
  case 'Px'
    g = trans2tform(xj.q * delta(1, 3));
    S = delta(4, 6);
    
  case 'Py'
    g = trans2tform(xj.q * delta(2, 3));
    S = delta(5, 6);
    
  case 'Pz'
    g = trans2tform(xj.q * delta(3, 3));
    S = delta(6, 6);
  
  case 'F'
    g = tform(xj.q([1,2,3,4]), xj([5,6,7]));
    S = eye(6, 6);
    
  otherwise
    g = tformunit();
    S = zeros(6, 0);
    
end

% Twist of joint
eta = S * xj.qdot;

% Twist velocity of joint
etadot = S * xj.qddot + ...
        ady(xk.eta) * eta;

% Build state vector of this transformation
y = [ ...
  g ; ...
  eta ; ...
  etadot ; ...
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
