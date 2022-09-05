function dxds = backward(s, k, d, f, p)%#codegen
%% BACKWARD Right-hand side of the path-backward ODE
%
% DKDS = BACKWARD(S, K, D, F, P)
%
% Inputs:
%
%   S                       Nx1 array of path coordinates.
%
%   K                       Kinematics structure with fields
%                             g       7xN
%                             eta     6xN
%                             etadot  6xN
%
%   D                       Deformation state structure with fields
%                             xi      6xN
%                             xidot   6xN
%                             xiddot  6xN
%
%   F                       Effort structure with fields
%                             f       6xN
%                             qa      QxN
%
%   P                       Parameter structure with fields
%                             rod     1x1
%                             time    1x1
%
% Outputs:
%
%   DKDS                    (25+Q)xN array of changes of state of backward ODE.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-09-05
% Changelog:
%   2022-09-05
%       * Simplify variable names of arguments passed
%   2022-08-29
%       * Update H1 documentation with missing dimensions of structure fields
%   2022-07-26
%       * Revert change from 2022-07-21 as this will now be handled in the outer
%       function calling. That is, the ODE defined here is exactly the same as
%       in the published model i.e.,
%       X = [ Q , R , ETA , ETADOT , LAMBDA , QA ]
%       * Unify order of arguments of all `KINEMATICS` and `VARIATION` functions
%       to receive kinematics, deformation, and possibly effort states
%       (respectively their variations thereof) as arguments
%   2022-07-21
%       * Change order of ODE and of ODE-state such that it is similar to the
%       spectral backward ODE i.e., indices 1:6 are LAMBDA while indices 6:(6+E)
%       are the QA
%   2022-05-02
%       * Update function signature to accept new COSSEROOTS.STATE structures
%       make function interface cleaner
%   2022-04-21
%       * Update ODE callbacks to new location in `cosseroots.ode.kinematics`
%       subpackage
%   2022-03-14
%       * Add argument `T`
%   2022-03-01
%       * Update H1 documentation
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

% BACKWARD(S, K, D, F, P)
narginchk(5, 5)

% BACKWARD(___)
% DKDS = BACKWARD(___)
nargoutchk(0, 1);



%% Algorithm

% Change of state
dxds = [ ...
       cosseroots.ode.kinematics.g(s, k, d, p)    ; ...   % 7 x 1
     cosseroots.ode.kinematics.eta(s, k, d, p)    ; ...   % 6 x 1
  cosseroots.ode.kinematics.etadot(s, k, d, p)    ; ...   % 6 x 1
  cosseroots.ode.kinematics.lambda(s, k, d, f, p) ; ...   % 6 x 1
      cosseroots.ode.kinematics.qa(s, k, d, f, p) ; ...   % Q x 1
];


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
