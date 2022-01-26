function varargout = reconstruction(rod, g0, qe, eta0, qedot, solver, varargin)%#codegen
%% RECONSTRUCTION 
%
% RECONSTRUCTION(ROD, G0, QE)
%
% RECONSTRUCTION(ROD, G0, QE, ETA0)
%
% RECONSTRUCTION(ROD, G0, QE, ETA0, QEDOT)
%
% RECONSTRUCTION(ROD, G0, QE, ETA0, QEDOT, SOLVER)
%
% RECONSTRUCTION(___, Name, Value)
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   G0                  Description of argument G0
%
%   QE                  Description of argument QE
%
%   ETA0                Description of argument ETA0
%
%   QEDOT               Description of argument QEDOT
%
%   SOLVER              Name of solver for reconstruction kinematics. Either
%                       `INTEGRAL` or `SPECTRAL`.
%
% Outputs:
%
%   SOL                 Description of argument SOL
%
% See also:
%   COSSEROOTS.KINEMATICS.BACKWARD COSSEROOTS.KINEMATICS.FORWARD



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-01-26
% Changelog:
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%   2022-01-24
%       * Allow arguments `ETA0` and `QEDOT` to be omitted, assumign them equal
%       to zero if not given
%   2022-01-18
%       * Add support for spectral integration of reconstruction ODE
%   2021-12-14
%       * Rename variables of generalized strains to `QE`, `QEDOT`, `QEDDOT`
%       respectively to reduce ambiguity of variable with conventional
%       generalized coordinates Q or with a quaternion Q
%   2021-12-13
%       * Change default values of `AbsTol` and `RelTol` to 1e-6
%   2021-11-30
%       * Update to new order of arguments
%       * Update to common syntax and replace tuple `(Q0, R0)` with `G0`
%   2021-11-05
%       * Move into package `boyer2021.kinematics`
%   2021-10-07
%       * Initial release



%% Parse arguments

% RECONSTRUCTION(ROD, G0, QE)
% RECONSTRUCTION(ROD, G0, QE, ETA0)
% RECONSTRUCTION(ROD, G0, QE, ETA0, QEDOT)
% RECONSTRUCTION(ROD, G0, QE, ETA0, QEDOT, SOLVER)
% RECONSTRUCTION(___, Name, Value)
narginchk(3, Inf);

% RECONSTRUCTION(___)
% SOL = RECONSTRUCTION(___)
% [T, Y] = RECONSTRUCTION(___)
% [T, Y, TE, YE, IE] = RECONSTRUCTION(___)
nargoutchk(0, 5);

% RECONSTRUCTION(ROD, G0, QE)
if nargin < 4 || isempty(eta0)
  eta0 = [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ];
end

% RECONSTRUCTION(ROD, G0, QE, ETA0)
if nargin < 5 || isempty(qedot)
  qedot = 0 .* qe;
end

% RECONSTRUCTION(ROD, G0, QE, ETA0, QEDOT)
% RECONSTRUCTION(ROD, G0, QE, ETA0, QEDOT, [], Name, Value, ...)
if nargin < 6 || isempty(solver)
  solver = 'integral';
end



%% Algorithm

% Dispatch
switch lower(solver)
  case 'spectral'
    [varargout{1:nargout}] = cosseroots.kinematics.spectral.reconstruction(rod, g0, qe, eta0, qedot, varargin{:});
    
  otherwise
    [varargout{1:nargout}] = cosseroots.kinematics.integral.reconstruction(rod, g0, qe, eta0, qedot, varargin{:});
    
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
