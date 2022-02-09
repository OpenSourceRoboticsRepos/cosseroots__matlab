function dxds = backward(rod, s, Q, r, xi, eta, xidot, etadot, xiddot, l, qa)%#codegen
%% BACKWARD Right-hand side of the path-backward ODE
%
% DXDS = BACKWARD(ROD, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, L, QA)
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   S                   Description of argument S
%
%   Q                   Description of argument Q
%
%   R                   Description of argument R
%
%   XI                  Description of argument XI
%
%   ETA                 Description of argument ETA
%
%   XIDOT               Description of argument XIDOT
%
%   ETADOT              Description of argument ETADOT
%
%   XIDDOT              Description of argument XIDDOT
%
%   L                   Description of argument L
%
%   QA                  Description of argument QA
%
% Outputs:
%
%   DXDS                Description of argument DXDS



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-07
% Changelog:
%   2022-02-07
%       * Fix H1 documentation
%       * Remove suffix `s` in all arguments
%   2022-02-03
%       * Move ODE scaling factor `ROD.LENGTH` into each sub-ODE function
%   2022-02-02
%       * Change interface of function to match other ODE functions taking all
%       evaluated entries of the rod kinematics at path S.
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%   2022-01-24
%       * Update syntax to match object's of class `BOYER2021.BODY.ROD`
%   2021-12-13
%       * Out-source components of ODE into separate functions in package's
%       private functions for easier re-use and code de-duplication
%       * Fix `NARGOUTCHK`
%   2021-11-30
%       * Update to new order of arguments
%       * Update to common syntax and replace tuple `(Q0, R0)` with `G0`
%   2021-11-12
%       * Use `QUATMAT` instead of `QUATMUL` to calculate change of rate of
%       quaternion
%   2021-11-05
%       * Move into package `boyer2021.kinematics`
%   2021-10-07
%       * Initial release



%% Parse arguments

% BACKWARD(ROD, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, L, QA)
narginchk(11, 11);

% BACKWARD(___)
% DXDS = BACKWARD(___)
nargoutchk(0, 1);



%% Algorithm

% Change of state
dxds = [ ...
       cosseroots.ode.g(rod, s, Q, r, xi, eta, xidot, etadot, xiddot) ; ...         % 7   x 1
     cosseroots.ode.eta(rod, s, Q, r, xi, eta, xidot, etadot, xiddot) ; ...         % 6   x 1
  cosseroots.ode.etadot(rod, s, Q, r, xi, eta, xidot, etadot, xiddot) ; ...         % 6   x 1
  cosseroots.ode.lambda(rod, s, Q, r, xi, eta, xidot, etadot, xiddot, l) ; ...      % 6   x 1
      cosseroots.ode.qa(rod, s, Q, r, xi, eta, xidot, etadot, xiddot, l, qa) ; ...  % nqe x 1
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
