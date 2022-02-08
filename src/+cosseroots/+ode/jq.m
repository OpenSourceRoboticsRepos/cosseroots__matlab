function djqds = jq(rod, s, Q, r, xi, eta, xidot, etadot, xiddot, jQ, jr, jeta, jetadot)%#codegen
%% JQ Differential equation of Quaternions with respect to path coordinate
%
% DJQDS = JQ(ROD, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, JQ, JR, JETA, JETADOT)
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
%   DQDS                    Description of argument DQDS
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

% JQ(ROD, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, JQ, JR, JETA, JETADOT)
narginchk(13, 13);

% JQ(___)
% DJQDS = JQ(___)
nargoutchk(0, 1);



%% Algorithm

% Quick variables
L = rod.Length;
nqe = rod.NQe;
z_4_3   = zeros(4, 3);
z_4_6   = zeros(4, 6);
z_4_nqe = zeros(4, nqe);

% Split strains into angular and linear strains
K = xi([1,2,3],:);
% G = xi([4,5,6],:);

% Jacobian of angular and linear strains
jxi = rod.B * cosseroots.basis(rod, s);
% Jacobian of angular and linear strains
jK = jxi([1,2,3],:);
% jG = jxi([4,5,6],:);

% Build matrices of quaternion ODE
[~, A_k] = quatmat([zeros(1, numel(s)) ; K]);
A_q = quatmat(Q);

% Matrix equation of derivatives
A = [ ...
  ... % d / d Q       % 4 x 4
    1 / 2 * A_k ...
  ... % d / d r       % 3 x 3
  , z_4_3 ...
  ... % d / d eta     % 6 x 6
  , z_4_6 ...
  ... % d / d etadot  % 6 x 6
  , z_4_6 ...
];

b = [ ...
  ... % d / d qe      % 4x
    1 / 2 * A_q * [ zeros(1, nqe) ; jK ] ...
  ... % d / d qedot
  , z_4_nqe ...
  ... % d / d qeddot
  , z_4_nqe ...
];

djqds_ = A * [ ...
  jQ ; ...      4 x 19
  jr ; ...      3 x 19
  jeta ; ...    6 x 19
  jetadot ; ... 6 x 19
];% + b;

% And scale and vectorize
djqds = L * djqds_;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
