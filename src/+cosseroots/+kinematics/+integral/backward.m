function varargout = backward(rod, t, g1, qe, eta1, qedot, eta1dot, qeddot, F1, options)%#codegen
%% BACKWARD 
%
% [S, Y] = BACKWARD(ROD, T, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, F1)
%
% [S, Y] = BACKWARD(ROD, T, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, F1, OPTIONS)
%
% SOL = BACKWARD(___)
%
% Inputs:
%
%   ROD                     Rod object.
%
%   T                       Scalar time at which to evaluate backward
%                           kinematics.
%
%   G1                      7x1 homogeneous transformations of configuration of
%                           distal cross section.
%
%   QE                      Ex1 vector of elastic positions.
%
%   ETA1                    6x1 vector of distal twists.
%
%   QEDOT                   Ex1 vector of elastic velocities.
%
%   ETA1DOT                 6x1 vector of distal twist velocities.
%
%   QEDDOT                  Ex1 vector of elastic accelerations.
%
%   F1                      Force on rod at S = 1 in local frame.
%
%   OPTIONS                 Options structure compatible with `ODEXY`.
%
% Outputs:
%
%   S                       Nx1 array of path coordinates.
%
%   Y                       Nx(25+E) array of rod's state.
%
%   SOL                     Solution structure that can be used with DEVAL to
%                           evaluate the state at intermediate points on the
%                           integrating interval.
%
% See also:
%   ODE45 ODESET COSSEROOTS.KINEMATICS.INTEGRAL.FORWARD
%   COSSEROOTS.KINEMATICS.INTEGRAL.RECONSTRUCTION



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-15
% Changelog:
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

% BACKWARD(ROD, T, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, F1)
% BACKWARD(ROD, T, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, F1, OPTIONS)
narginchk(9, 10);

% BACKWARD(___)
% SOL = BACKWARD(___)
% [T, Y] = BACKWARD(___)
nargoutchk(0, 2);

% BACKWARD(ROD, T G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, F1)
if nargin < 10 || isempty(options)
  options = struct();
end



%% Algorithm

% Default options to ODE solver
defaultopt = struct( ...
    'AbsTol', 1e-6 ...
  , 'RelTol', 1e-6 ...
);
[options, sensitvity] = odearguments(defaultopt, options);

% Parameter state
p = bundle(rod.MassMatrix, qe, qedot, qeddot);

% Quick variables
nqe = rod.NQe;

% Convert transformation of rod tip into quaternion and into position
Q1 = tform2quat(g1(:,1));
R1 = tform2rotm(g1(:,1));
r1 = tform2trans(g1(:,1));

% Transform distal force in global frame into body frame
% @TODO Change F1 to be a callback of form F1(T, G1, ETA1)
F10 = transpose(adg(quat2tform(Q1))) * F1(:,1);

% Initial state
x0 = [ ...
  Q1(:,1) ; ...           % 4   x 1 
  r1(:,1) ; ...           % 3   x 1
  eta1(:,1) ; ...         % 6   x 1
  eta1dot(:,1) ; ...      % 6   x 1
  F10 ; ...               % 6   x 1
  zeros(nqe, 1) ; ...     % nqe x 1
];

% Span of integration
xspan = [ 1.0 , 0.0 ];

% Setup ODE function for sensitivity ODE
if sensitvity
  % Obtain initial values of ODE from given initial values
  [jy0, jp] = initial_jacobians(rod, t, g1, eta1, eta1dot, F1);
  
  % Push initial state of sensitivities into state vector
  x0 = [ x0 , jy0 , jp ];
  x0 = x0(:);
  
  odefun = @cosseroots.ode.sensitivity.backward;

% Setup ODE function for non-sensitivity ODE
else
  odefun = @cosseroots.ode.backward;
  
end

% Integrate
[varargout{1:nargout}] = ode45( ...
    @(s, x) odewrapper(odefun, rod, t, s, x, p, sensitvity) ...
  , xspan ...
  , x0 ...
  , odeset(options) ...
);


end


function dxds = odewrapper(odefun, rod, t, s, x, p, sensitivity)
%% ODEWRAPPER



% Quick variables
nqe = rod.NQe;

% Get elastic coordinates
[~, qe, qedot, qeddot] = unbundle(p, [6, 6], nqe, nqe, nqe);

% Evaluate strains
[xi, xidot, xiddot] = cosseroots.kinematics.strains(rod, s, qe, qedot, qeddot);

% Get configuration and Jacobian matrices from state vector
ny = 25 + nqe;
np = 3 * nqe;
[Q, r, eta, etadot, l, qa, dy_dy0, dy_dp] = unbundle(x, 4, 3, 6, 6, 6, nqe, [ny, ny], [ny, np]);

% Dispatch to ODE function including sensitivity matrices
if sensitivity
  % Split padded solution Jacobian into its sub-Jacobians
  [jQ, jr, jeta, jeteadot, jl, jqa] = splitjy0(dy_dy0);
  
  % Split padded parameter Jacobian into its sub-Jacobians
  [jqe, jqedot, jqeddot] = splitjp(dy_dp, nqe);
  
  % SENSITIVITY.BACKWARD(ROD, T, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, L, QA, JQ, JR, JQE, JETA, JQEDOT, JETADOT, JQEDDOT)
  dxds =          odefun(rod, t, s, Q, r, xi, eta, xidot, etadot, xiddot, l, qa, jQ, jr, jqe, jeta, jqedot, jeteadot, jqeddot, jl, jqa);
  
% Dispatch to ODE function without sensitivity
else
  %    BACKWARD(ROD, T, S, Q, R, XI, ETA, XIDOT, ETADOT, XIDDOT, L, QA)
  dxds = odefun(rod, t, s, Q, r, xi, eta, xidot, etadot, xiddot, l, qa);
  
end


end


function [jy0, jp0] = initial_jacobians(rod, t, g1, eta1, eta1dot, F1)
%% INITIAL_JACOBIANS



% Quick variables
nqe = rod.NQe;

% Initial Jacobians given
if size(g1, 2) > 1
  g1_ = g1(:,1);
  g1(:,1) = [];
  eta1(:,1) = [];
  eta1dot(:,1) = [];
  jf1 = zeros(6, 19 + 3 * nqe);

  % Calculate initial value of Jacobian of F_LAMBDA
  % Derivative of rotation matrix WRT quaternions
  jr = quat2rotmjac(tform2quat(g1_));
  % Adjoint transformation of these rotation matrices
  gjr = cat(1, cat(2, jr, zeros(3, 1, 4)), cat(2, zeros(1, 3, 4), ones(1, 1, 4)));
  % And multiply each derivative with the distal force
%   j0(19 + [1,2,3,4,5,6],[1,2,3,4]) = permute(pagemult(permute(adg(gjr), [2, 1, 3]), F1), [1, 3, 2]);
  % Derivative of Lambda with respect to only the distal force
%   j0(19 + [1,2,3,4,5,6],19 + [1,2,3,4,5,6]) = transpose(adg(blkdiag(tform2rotm(g1_), 0)));
%   jf1(:,[1,2,3,4]) = permute(pagemult(permute(adg(gjr), [2, 1, 3]), F1), [1, 3, 2]);
  
  drqd = quat2rotmjac(tform2quat(g1_));
  dQdy0 = tform2quat(g1);
  dR1dy0 = drqd .* permute(dQdy0, [3, 4, 1, 2]);
  
  for iy0 = 1:size(g1, 2)
    for iq = 1:4
      nr = 1;
      jr = drqd(:,:,iq) * dQdy0(iq,iy0);
      gjr = cat(1, cat(2, jr, zeros(3, 1, nr)), cat(2, zeros(1, 3, nr), ones(1, 1, nr)));
      gjr = blkdiag(jr, 1);
      jf1(:,iy0) = jf1(:,iy0) + transpose(adg(gjr)) * F1;
    end
  end
  
%   % Build initial Jacobian from sub-Jacobians
%   j0 = [ ...
%     g1(:,1:19)      , zeros(7, 6)   , zeros(7, nqe) , g1(:,20:end)        ; ...
%     eta1(:,1:19)    , zeros(6, 6)   , zeros(6, nqe) , eta1(:,20:end)      ; ...
%     eta1dot(:,1:19) , zeros(6, 6)   , zeros(6, nqe) , eta1dot(:,20:end)   ; ...
%     zeros(6, 19)    , eye(6, 6)     , zeros(6, nqe) , zeros(6, 3 * nqe)   ; ...
%     zeros(nqe, 19)  , zeros(nqe, 6) , eye(nqe, nqe) , zeros(nqe, 3 * nqe) ; ...
%   ];
  
  % Build initial Jacobian from sub-Jacobians
  j0 = [ ...
    g1(:,1:19)      , zeros(7, 6)                                   , zeros(7, nqe) , g1(:,20:end)        ; ...
    eta1(:,1:19)    , zeros(6, 6)                                   , zeros(6, nqe) , eta1(:,20:end)      ; ...
    eta1dot(:,1:19) , zeros(6, 6)                                   , zeros(6, nqe) , eta1dot(:,20:end)   ; ...
    jf1(:,1:19)     , transpose(adg(blkdiag(tform2rotm(g1_), 1)))   , zeros(6, nqe) , jf1(:,20:end)       ; ...
    zeros(nqe, 19)  , zeros(nqe, 6)                                 , eye(nqe, nqe) , zeros(nqe, 3 * nqe) ; ...
  ];

% No initial Jacobians given, so we will guess them
else
  j0 = [ eye(25 + nqe, 25 + nqe) , zeros(25 + nqe , 3 * nqe) ];

  % Calculate initial value of Jacobian of F_LAMBDA
  % Derivative of rotation matrix WRT quaternions
  jr = quat2rotmjac(tform2quat(g1));
  % Adjoint transformation of these rotation matrices
  gjr = cat(1, cat(2, jr, zeros(3, 1, 4)), cat(2, zeros(1, 3, 4), ones(1, 1, 4)));
  % And multiply each derivative with the distal force
  j0(19 + [1,2,3,4,5,6],[1,2,3,4]) = permute(pagemult(permute(adg(gjr), [2, 1, 3]), F1), [1, 3, 2]);
  % Derivative of Lambda with respect to only the distal force
  j0(19 + [1,2,3,4,5,6],19 + [1,2,3,4,5,6]) = transpose(adg(blkdiag(tform2rotm(g1), 1)));
  
end

% Split into Jacobian WRT initial state and wrt parameters
jy0 = j0(:,1:(25+nqe));
jp0 = j0(:,(25+nqe+1):end);


end


%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
