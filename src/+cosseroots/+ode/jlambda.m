function djlambdads = jlambda(rod, s, Q, r, xi, eta, xidot, etadot, xiddot, l, jQ, jr, jeta, jetadot, jl)%#codegen
%% JLAMBDA Differential equation of accelerations with respect to twists
%
% DJLAMBDADS = JLAMBDA(ROD, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, LAMBDA, JQ, JR, JETA, JETADOT, JLAMBDA)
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
%   DJLAMBDADS              Description of argument DJLAMBDADS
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

% JLAMBDA(ROD, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, LAMBDA, JQ, JR, JETA, JETADOT, JLAMBDA)
narginchk(15, 15);

% JLAMBDA(___)
% DJLAMBDADS = JLAMBDA(___)
nargoutchk(0, 1);



%% Algorithm

% Quick variables
L = rod.Length;
M = rod.MassMatrix;
nqe = rod.NQe;
e_6_6   = eye(6, 6);
% z_6_3   = zeros(6, 3);
% z_6_4   = zeros(6, 4);
z_6_nqe = zeros(6, nqe);
phi = cosseroots.basis(rod, s);
B = rod.B;

% Jacobian of strains wrt elastic coordinates
jxi    = permute(pagemult(-B, phi), [2, 1, 3]);
jxidot = permute(pagemult(-B, phi), [2, 1, 3]);

% Jacobian of distributed forces
[~, jF] = cosseroots.forces.distributed(rod, s, cart2tform(quat2rotm(Q), r), eta);

A = [ ...
  ... % d / d Q
    jF(:,0 + [1,2,3,4]) ...
  ... % d / d r
  , jF(:,4 + [1,2,3]) ...
  ... % d / d eta
  , permute(pagemult(ady(e_6_6), M * eta), [1, 3, 2]) + ...
    - permute(ady(eta), [2, 1]) * M ...
    + jF(:,4 + 3 + [1,2,3,4,5,6])...
  ... % d / d etadot
  , M ...
  ... % d / d lambda
  , permute(ady(xi), [2, 1, 3]) ...
];

b = [ ...
  ... % d / d qe
    permute(pagemult(permute(ady(jxi), [2, 1, 3]), l), [1, 3, 2]) ...
  ... % d / d qedot
  , permute(pagemult(-ady(jxidot), eta), [1, 3, 2]) ...
  ... % d / d qeddot
  , z_6_nqe ...
];

djlambdads_ = A * [ ...
  jQ ; ...      4 x 25
  jr ; ...      3 x 25
  jeta ; ...    6 x 25
  jetadot ; ... 6 x 25
  jl ; ...      6 x 25
];% + b;

% And scale and vectorize
djlambdads = L * djlambdads_;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
