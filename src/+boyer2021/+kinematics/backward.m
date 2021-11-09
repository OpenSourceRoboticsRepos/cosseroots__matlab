function varargout = backward(rod, Q1, r1, eta1, eta1dot, q, qdot, qddot, F1, varargin)%#codegen
%% BACKWARD 
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   Q1                  Description of argument Q1
%
%   R1                  Description of argument R1
%
%   ETA1                Description of argument ETA1
%
%   ETA1DOT             Description of argument ETA1DOT
%
%   Q                   Description of argument Q
%
%   QDOT                Description of argument QDOT
%
%   QDDOT               Description of argument QDDOT
%
%   F1                  Description of argument F1
%
% Outputs:
%
%   SOL                 Description of argument SOL



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2021-11-05
% Changelog:
%   2021-11-05
%       * Move into package `boyer2021.kinematics`
%   2021-10-07
%       * Initial release



%% Parse arguments

% BACKWARD(ROD, Q1, R1, ETA1, ETA1DOT, Q, QDOT, QDDOT)
% BACKWARD(ROD, Q1, R1, ETA1, ETA1DOT, Q, QDOT, QDDOT, [], Name, Value)
narginchk(8, Inf);

% BACKWARD(___)
% SOL = BACKWARD(___)
% [T, Y] = BACKWARD(___)
% [T, Y, TE, YE, IE] = BACKWARD(___)
nargoutchk(0, 5);



%% Do your code magic here

% Parameter state
p = boyer2021.pack_p(rod, q, qdot, qddot);

% Transformation from global to body coordinates
R1 = quat2rotm(Q1);
leverF1 = zeros(3, 1);
% Ad = eye(6, 6);
Ad = boyer2021.adginv(leverF1, R1);
% Ad = boyer2021.adg(leverF1, R1);

% Initial state
x0 = [ ...
  Q1 ; ...
  r1 ; ...
  eta1 ; ...
  eta1dot ; ...
  Ad * F1 ; ...
  zeros(numel(q), 1) ; ...
];

% Span of integration
xspan = [ 1.0 , 0.0 ];

% ODE options merged with user-defined options
opts = {'AbsTol', 1e-9, 'RelTol', 1e-9};
opts = [opts, varargin];

% Integrate
[varargout{1:max(1, nargout)}] = ode45( ...
    @(s, x) boyer2021.kinematics.backward_oderhs(rod, s, x, p) ...
  , xspan ...
  , x0 ...
  , odeset(opts{:}) ...
);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
