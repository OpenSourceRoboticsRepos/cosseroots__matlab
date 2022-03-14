function varargout = forward(rod, t, g0, qe, eta0, qedot, eta0dot, qeddot, ~, options)%#codegen
%% FORWARD 
%
% FORWARD(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT)
%
% FORWARD(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F0)
%
% FORWARD(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F0, OPTIONS)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate forward kinematics.
%
%   G0                      7x1 homogeneous transformation paramter of
%                           configuration of proximal cross section.
%
%   QE                      Ex1 vector of elastic positions.
%
%   ETA0                    6x1 vector of proximal twists.
%
%   QEDOT                   Ex1 vector of elastic velocities.
%
%   ETA0DOT                 6x1 vector of proximal twist velocities.
%
%   QEDDOT                  Ex1 vector of elastic accelerations.
%
%   F0                      Force on rod at S = 0 in local frame.
%
%   OPTIONS                 Options structure for the underlying kinematics
%                           solver algorithm. In case of an `INTEGRAL` solver,
%                           the options structure must be valid ODE solver
%                           options. In case of a `SPECTRAL` solver, the options
%                           structure must match the options provided by
%                           ODESPEC.
%
% Outputs:
%
%   S                       Nx1 array of path coordinates.
%
%   Y                       Kx19 array of rod's state.
%
%   SOL                     Solution structure that can be used with DEVAL to
%                           evaluate the state at intermediate points on the
%                           integrating interval.
%
% See also:
%   COSSEROOTS.KINEMATICS.BACKWARD COSSEROOTS.KINEMATICS.RECONSTRUCTION ODESET
%   ODE45 ODESPEC



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-14
% Changelog:
%   2022-03-14
%       * Add argument `T`
%   2022-03-11
%       * Update H1 documentation: fix help for dimensions of inputs/outputs
%   2022-03-02
%       * Replace `FEVAL` by calling directly the function handle
%   2022-03-01
%       * Update H1 documentation
%   2022-02-02
%       * Replace argument `VARARGIN` by `OPTIONS` structure
%       * Remove argument `SOLVER` and replace by checking `KINEMATICSSOLVER`
%       property of `ROD` object.
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%   2022-01-18
%       * Add support for spectral integration of reconstruction ODE
%   2022-01-18
%       * Rename argument `F1` to `F0` to correctly match model variable name
%   2021-12-14
%       * Rename variables of generalized strains to `QE`, `QEDOT`, `QEDDOT`
%       respectively to reduce ambiguity of variable with conventional
%       generalized coordinates Q or with a quaternion Q
%   2021-12-13
%       * Change default values of `AbsTol` and `RelTol` to 1e-6
%   2021-11-30
%       * Update to new order of arguments
%       * Update to common syntax and replace tuple `(Q0, R0)` with `G0`
%   2021-11-12
%       * Add "fake" argument `F1` to have interface be same with
%       `BOYER2021.KINEMATICS.BACKWARD`
%   2021-11-05
%       * Move into package `boyer2021.kinematics`
%   2021-10-07
%       * Initial release



%% Parse arguments

% FORWARD(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT)
% FORWARD(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F0)
% FORWARD(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F0, OPTIONS)
narginchk(8, 10);

% FORWARD(___)
% SOL = FORWARD(___)
% [T, Y] = FORWARD(___)
nargoutchk(0, 3);

% FORWARD(ROD, T, GO, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, [])
% FORWARD(ROD, T, GO, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, [], ...)
if nargin < 9
  F0 = [];
end

% FORWARD(ROD, T, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F0)
if nargin < 10 || isempty(options)
  options = struct();
end



%% Algorithm

% Evaluate forward kinematics with the correct callback depending on the rod's kinematics
% solver property
fun = str2func(['cosseroots.kinematics.' , rod.KinematicsSolver , '.forward']);
[varargout{1:nargout}] = fun( ...
    rod ...
  , t ...
  , g0, qe ...
  , eta0, qedot ...
  , eta0dot, qeddot ...
  , [] ...
  , options ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
