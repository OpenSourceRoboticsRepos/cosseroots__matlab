function djetads = jeta(rod, s, Q, r, xi, eta, xidot, etadot, xiddot, jQ, jr, jeta, jetadot)%#codegen
%% JETA Differential equation of twists with respect to path coordinate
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
%   DJETADS                 Description of argument DJETADS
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

% JETA(ROD, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, JQ, JR, JETA, JETADOT)
narginchk(13, 13);

% JETA(___)
% DJETAS = ETA(___)
nargoutchk(0, 1);



%% Algorithm

% Quick variables
L = rod.Length;
nqe = rod.NQe;
z_6_3   = zeros(6, 3);
z_6_4   = zeros(6, 4);
z_6_6   = zeros(6, 6);
z_6_nqe = zeros(6, nqe);
phi = cosseroots.basis(rod, s);
B = rod.B;

% Jacobian of strains wrt elastic coordinates
jxi    = pagemult(-B, phi);
jxidot = pagemult(-B, phi);

A = [ ...
  ... % d / d Q
    z_6_4 ...
  ... % d / d r
  , z_6_3 ...
  ... % d / d eta
  , -ady(xi) ...
  ... % d / d etadot
  , z_6_6 ...
];

b = [ ...
  ... % d / d qe
    permute(pagemult(-ady(jxi), eta), [1, 3, 2]) ...
  ... % d / d qedot
  , jxidot ...
  ... % d / d qeddot
  , z_6_nqe ...
];

djetads_ = A * [ ...
  jQ ; ...      4 x 19
  jr ; ...      3 x 19
  jeta ; ...    6 x 19
  jetadot ; ... 6 x 19
]; %+ b;

% And scale and vectorize
djetads = L * djetads_;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
