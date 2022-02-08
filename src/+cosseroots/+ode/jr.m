function djrds = jr(rod, s, Q, r, xi, eta, xidot, etadot, xiddot, jQ, jr, jeta, jetadot)%#codegen
%% JR Differential equation of positions with respect to path coordinate
%
% DJRDS = JR(ROD, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, JQ, JR, JETA, JETADOT)
%
% Inputs:
%
%   ROD                     Description of argument ROD
% 
%   S                       Description of argument S
%
%   Q                       Description of argument Q
%
%   R                       Description of argument R
%
%   XI                      Description of argument XI
%
%   ETA                     Description of argument ETA
%
%   XIDOT                   Description of argument XIDOT
%
%   ETADOT                  Description of argument ETADOT
%
%   XIDDOT                  Description of argument XIDDOT
%
% Outputs:
%
%   DRDS                    Description of argument DRDS
%
%   A                       Description of argument A
%
%   B                       Description of argument B



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-07
% Changelog:
%   2022-02-07
%       * Initial release



%% Parse arguments

% JR(ROD, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, JQ, JR, JETA, JETADOT)
narginchk(13, 13);

% JR(___)
% DJRDS = JR(___)
nargoutchk(0, 1);



%% Algorithm

% Quick variables
L = rod.Length;
nqe = rod.NQe;
z_3_3   = zeros(3, 3);
z_3_6   = zeros(3, 6);
z_3_nqe = zeros(3, nqe);

phi = cosseroots.basis(rod, s);
B = rod.B;

Q = quatnormalized(Q);

% Rotation matrix
R = quat2rotm(Q);
% Derivative of rotation matrix wrt to Quaternion
dR = quat2rotmjac(Q);

% Split strains into angular and linear strains
% K = xi([1,2,3],:);
G = xi([4,5,6],:);

% Jacobian of strains wrt elastic coordinates
jxi    = permute(pagemult(-B, phi), [2, 1, 3]);
% jxidot = permute(pagemult(-B, phi), [2, 1, 3]);

% Jacobian of angular and linear strains
% jK = jxi([1,2,3],:);
jG = jxi([4,5,6],:);

% Matrix equation of derivatives
A = [ ...
  ... % d / d Q
    permute(dR(:,1,:) * G(1) + dR(:,2,:) * G(2) + dR(:,3,:) * G(3), [1, 3, 2]) ...
  ... permute(sum(dR .* permute(G, [2, 1, 3]), 2), [1, 3, 2]) ...
    ... permute(pagemult(dR, G), [1, 3, 2]) ...
  ... % d / d r
  , z_3_3 ...
  ... % d / d eta
  , z_3_6 .....
  ... % d / d etadot
  , z_3_6 ...
];
b = [ ...
  ... % d / d qe
    R * jG ...
  ... % d / d qedot
  , z_3_nqe ...
  ... % d / d qeddot
  , z_3_nqe ...
];

djrds_ = A * [ ...
  jQ ; ...      4 x 19
  jr ; ...      3 x 19
  jeta ; ...    6 x 19
  jetadot ; ... 6 x 19
];% + b;

% And scale and vectorize
djrds = L * djrds_;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
