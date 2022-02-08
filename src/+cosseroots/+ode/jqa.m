function djqads = jqa(rod, s, Q, r, xi, eta, xidot, etadot, xiddot, l, qa, jQ, jr, jeta, jetadot, jl, jqa)%#codegen
%% JQA Differential equation of generalized strains with respect to path coordinate
%
% DJQADS = JQA(ROD, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, LAMBDA, QA, JQ, JR, JETA, JETADOT, JLAMBDA, JQA)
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
%   LAMBDA                  Description of argument LAMBDA
%
%   QA                      Description of argument QA
%
% Outputs:
%
%   JDQADS                  Description of argument DJQADS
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

% JQA(ROD, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, LAMBDA, QA, JQ, JR, JETA, JETADOT, JLAMBDA, JQA)
narginchk(17, 17);

% JQA(___)
% DJQADS = JQA(___)
nargoutchk(0, 1);



%% Algorithm

% Quick variables
L = rod.Length;
nqe = rod.NQe;
z_nqe_3   = zeros(nqe, 3);
z_nqe_4   = zeros(nqe, 4);
z_nqe_6   = zeros(nqe, 6);
z_nqe_nqe = zeros(nqe, nqe);
phi = cosseroots.basis(rod, s);
B = rod.B;

A = [ ...
  ... % d / d Q
    z_nqe_4 ...
  ... % d / d r
  , z_nqe_3 ...
  ... % d / d eta
  , z_nqe_6 ...
  ... % d / d etadot
  , z_nqe_6 ...
  ... % d / d lambda
  , permute(pagemult(-B, phi), [2, 1, 3]) ...
  ... % d / d qa
  , z_nqe_nqe ...
];

b = [ ...
  ... % d / d qe
    z_nqe_nqe ...
  ... % d / d qedot
    z_nqe_nqe ...
  ... % d / d qeddot
  , z_nqe_nqe ...
];

djqads_ = A * [ ...
  jQ ; ...      4 x (25 + Q)
  jr ; ...      3 x (25 + Q)
  jeta ; ...    6 x (25 + Q)
  jetadot ; ... 6 x (25 + Q)
  jl ; ...      6 x (25 + Q)
  jqa ; ...     6 x (25 + Q)
];% + b;

% And scale and vectorize
djqads = L * djqads_;


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
