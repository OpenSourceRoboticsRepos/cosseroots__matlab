function [F0, Qa] = backward(rod, t, k, q, F1, options)%#codegen
%% BACKWARD Perform backward integration of forces and generalized strains
%
% [F0, QA] = BACKWARD(ROD, T, K, Q, F1) integrates the backward ODE on the decreasing
% interval S = [ 1.0 , 0.0 ] for distal state K, elastic coordinates Q, and
% under distal load F1 in body coordinates.
%
% [F0, QA] = BACKWARD(ROD, T, K, Q, F1, OPTIONS) additionally passes options structure
% to the underlying ODExy integrator.
%
% To obtain any of the kinematic quantities (G, ETA, ETADOT) at arbitrary
% positions along the rod, use the function `KINEMATICS.RECONSTRUCTION` with
% appropriate inputs to reconstruct these quantities.
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate backward
%                           kinematics.
%
%   K                       Kinematic state structure with fields
%                             g       7x1
%                             eta     6x1
%                             etadot  6x1
%
%   Q                       Joint state structure with fields
%                             q       Ex1
%                             qd      Ex1
%                             qddot   Ex1
%
%   F1                      6x1 vector of distal force in body frame.
%
%   OPTIONS                 Options structure compatible with `ODEXY`.
%
% Outputs:
%
%   F0                      6x1 vector of actuation forces at proximal cross
%                           section s == 0.v
%
% See also:
%   ODE45 ODESET COSSEROOTS.KINEMATICS.INTEGRAL.FORWARD
%   COSSEROOTS.KINEMATICS.INTEGRAL.RECONSTRUCTION
%   COSSEROOTS.KINEMATICS.RECONSTRUCTION



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-08-01
% Changelog:
%   2022-08-01
%       * Fix incorrect sign of output values of backward kinematics projection
%   2022-07-26
%       * Change behavior of function: Now only returns one output which is the
%       result of the forward projection through the rod. To obtain all of the
%       kinematic quantities (G, ETA, ETADOT) along the rod path, the user
%       should use `KINEMATICS.RECONSTRUCTION` from now on.
%       * Revert change from 2022-07-21: ODE of backward projection is now again
%       in the format of the published work i.e.,
%       X = [ Q , R , ETA , ETADOT , LAMBDA , QA ]
%   2022-07-21
%       * Change order of ODE and of ODE-state such that it is similar to the
%       spectral backward ODE i.e., indices 1:6 are LAMBDA while indices 6:(6+E)
%       are the QA
%   2022-05-02
%       * Update function signature to accept new COSSEROOTS.STATE structures
%       make function interface cleaner
%   2022-04-21
%       * Remove option `Sensitivity` since this is now in package
%       `cosseroots.sensitivity`
%   2022-03-15
%       * Update to respect new location of sensitivity ODE
%   2022-03-14
%       * Add argument `T`
%   2022-03-11
%       * Update H1 documentation: fix help for dimensions of inputs/outputs
%       * Update H1 documentation
%       * Replace all occurences of `HTP*` with `TFORM*` to stay consistent with
%       MATLAB's robotics toolbox
%   2022-03-04
%       * Replace uses of `FEVAL` with calling directly the function handle
%   2022-03-01
%       * Update H1 documentation
%   2022-02-15
%       * Fix bug in calculation of initial values of Jacobian for sensitivity
%       ODE
%       * Renaming of internal variables
%   2022-02-14
%       * Add support for providing values of Jacobian WRT X at distal end. This
%       is needed to correctly populate the TIDM
%       * Replace homogeneous transformation matrices by their parameter vector.
%       This now makes use of `htp*` instead of `tform*` functions
%       * Remove normalization of quaternions
%   2022-02-10
%       * Unify code and outsorce splitting of solution Jacobians into `SPLITJY`
%       and `SPLITJP`
%   2022-02-09
%       * Add support for Jacobian with respect to elastic coordinates
%   2022-02-03
%       * Mark all arguments required as this is the lowest-level function of
%       the kinematics model. The caller must know what they're doing.
%   2022-02-02
%       * Replace argument `VARARGIN` by `OPTIONS` structure
%   2022-02-01
%       * Introduce function `ODEWRAPPER` to unify call to ODE functions taking
%       state vector X and parameter vector P but internally requiring the rod's
%       resolved kinematic properties
%       * Update H1 documentation
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%       * Replace `BOYER2021.TFORM2CART` by `TFORM2CART`
%   2022-01-24
%       * Update syntax to match object's of class `BOYER2021.BODY.ROD`
%   2022-01-20
%       * Initial release



%% Parse arguments

% BACKWARD(ROD, T, K, Q, F1)
% BACKWARD(ROD, T, K, Q, F1, OPTIONS)
narginchk(5, 6);

% BACKWARD(___)
% [F0, QA] = BACKWARD(___)
nargoutchk(2, 2);

% BACKWARD(ROD, T, K, Q, F1)
if nargin < 6 || isempty(options)
  options = struct();
end



%% Algorithm

% Default options to ODE solver
defaultopt = struct( ...
    'AbsTol', 1e-6 ...
  , 'RelTol', 1e-6 ...
  , 'Solver', @ode45 ...
);
[options, solver, config] = cosseroots.ode.arguments(mergestructs(defaultopt, options));

% Number of...
nq = rod.NQ;

% Parameter structure
p_ = struct( ...
    'rod'  , rod ...
  , 'time' , t ...
  , 'nq'   , nq ...
);



%% Integration

% Initial state
x0 = [ ...
  k(:,1) ; ...
  F1(:,1) ; ...
  zeros(rod.NQ, 1) ; ...
];

% Span of integration
xspan = [ 1.0 , 0.0 ];

% Integrate
[~, yout] = solver( ...
    @odewrapper ...
  , xspan ...
  , x0 ...
  , odeset(options) ...
  , q, p_ ...
);



%% Make Outputs

% Get result at the last point
y0 = transpose(yout(end,(19 + 1):end));

F0 = -y0(1:6);
Qa = -y0(7:end) + ...
                + rod.GeneralizedDampingMatrix   * j2qdot(q) + ...
                + rod.GeneralizedStiffnessMatrix * j2q(q);

end


function dkds = odewrapper(s, x, q, p)
%% ODEWRAPPER
%
% Inputs:
%
%   S                       Scalar path coordinate.
%
%   K                       Kinematic state with values
%                             [ G ; ETA ; ETADOT ; LAMBDA ; QA ]
%
%   Q                       Joint state structure with fields
%                             q       Ex1
%                             qd      Ex1
%                             qddot   Ex1
%
%   P                       Parameter structure with fields
%                             rod     Rod object
%                             time    1x1
%
% Outputs:
%
%   DXDS                    (25+E)x1 array of change of states.



% Turn array into rigid body structure
k = makestate('kinematics', x(1:19), []);
e = makestate('effort', x((19 + 1):end), []);

% Evaluate strains
[xi, xidot, xiddot] = cosseroots.kinematics.strains( ...
    p.rod ...
  , s ...
  , j2q(q), j2qdot(q), j2qddot(q) ...
);

% Build state of deformation coordinates
d = makestate('deformation', xi, xidot, xiddot);

% Call ODE
dkds = cosseroots.ode.kinematics.backward(s, k, d, e, p);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
