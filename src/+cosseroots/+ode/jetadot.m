function djetadotds = jetadot(rod, s, Q, r, xi, eta, xidot, etadot, xiddot, jQ, jr, jeta, jetadot)%#codegen
%% ETADOT Differential equation of accelerations with respect to twists
%
% DJETADS = JETA(ROD, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, JQ, JR, JETA, JETADOT)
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
%   DJETADOTDS              Description of argument DJETADOTDS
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

% JETADOT(ROD, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, JQ, JR, JETA, JETADOT)
narginchk(13, 13);

% JETADOT(___)
% DJETDOTAS = JETADOT(___)
nargoutchk(0, 1);



%% Algorithm

% Quick variables
L = rod.Length;
nqe = rod.NQe;
z_6_3   = zeros(6, 3);
z_6_4   = zeros(6, 4);
phi = cosseroots.basis(rod, s);
B = rod.B;

% Jacobian of strains wrt elastic coordinates
jxi     = permute(pagemult(-B, phi), [2, 1, 3]);
jxidot  = permute(pagemult(-B, phi), [2, 1, 3]);
jxiddot = permute(pagemult(-B, phi), [2, 1, 3]);

A = [ ...
  ... % d / d Q
    z_6_4 ...
  ... % d / d r
  , z_6_3 ...
  ... % d / d eta
  , -ady(xidot) ...
  ... % d / d etadot
  , -ady(xi) ...
];

% b = [ ...
%   ... % d / d qe
%     permute(pagemult(-ady(jxi), etadot), [1, 3, 2]) ...
%   ... % d / d qedot
%   , permute(pagemult(-ady(jxidot), eta), [1, 3, 2]) ...
%   ... % d / d qeddot
%   , jxiddot ...
% ];

djetadotds_ = A * [ ...
  jQ ; ...      4 x 19
  jr ; ...      3 x 19
  jeta ; ...    6 x 19
  jetadot ; ... 6 x 19
];% + b;

% And scale and vectorize
djetadotds = L * djetadotds_;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
