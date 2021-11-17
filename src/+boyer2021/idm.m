function [F0, Qa] = idm(rod, q, qdot, qddot, g0, eta0, eta0dot, F1)%#codegen
%% IDM 
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   Q                   Description of argument Q
%
%   QDOT                Description of argument QDOT
%
%   QDDOT               Description of argument QDDOT
%
%   G0                  Description of argument G0
%
%   ETA0                Description of argument ETA0
%
%   ETA0DOT             Description of argument ETA0DOT
%
%   F1                  Description of argument F1
%
% Outputs:
%
%   F0                  Description of argument F0
%
%   QA                  Description of argument QA



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2021-10-07
% Changelog:
%   2021-10-07
%       * Initial release



%% Do your code magic here

% IDM(ROD, Q, QDOT, QDDOT, G0, ETA0, ETA0DOT)
% IDM(ROD, Q, QDOT, QDDOT, G0, ETA0, ETA0DOT, F1)
narginchk(7, 8);

% IDM(___)
% F0QA = IDM(___)
% [F0, QA] = IDM(___)
nargoutchk(0, 2);

% IDM(ROD, Q, QDOT, QDDOT, G0, ETA0, ETA0DOT)
if nargin < 8 || isempty(F1)
  F1 = zeros(6, 1);
end

% Number of generalized coordinates
nq = rod.NQ;

% Split initial configuration into rotation (as quaternion) and position
Q0 = g0(0 + [1,2,3,4]);
r0 = g0(4 + [1,2,3]);

% Forward integrate kinematic field from base (s = 0) to tip (s = 1) to obtain
% solution at distal end (s = 1)
[~, y_1] = boyer2021.kinematics.forward(rod, Q0, r0, eta0, eta0dot, q, qdot, qddot);
y_1     = transpose(y_1(end,:));
Q1      = y_1( 0 + [1,2,3,4]);
r1      = y_1( 4 + [1,2,3]);
eta1    = y_1( 7 + [1,2,3,4,5,6]);
eta1dot = y_1(13 + [1,2,3,4,5,6]);

% Backward integrate from tip (s = 1) to base (s = 0) to obtain external wrench 
[~, y_0] = boyer2021.kinematics.backward(rod, Q1, r1, eta1, eta1dot, q, qdot, qddot, F1);
y_0     = transpose(y_0(end,:));

% Evaluate root wrench and generalized internal forces
% Y_0 = [ Q0(4x1) , R0(3x1) , ETA0(6x1) , ETA0DOT(6x1) , F0(6x1) , QA(Nx1) ]
idx0 = 4 + 3 + 6 + 6;
% F0 = -y_0( ( idx0 + ([1,2,3,4,5,6]) ) );
% Qa = +y_0( ( idx0 + 6 + 1 ):end );
[~, F0, Qa] = unbundle(y_0, idx0, 6, nq);
F0 = -F0;
Qa = -Qa; % TODO: stable but incorrect
% Qa = +Qa; % TODO: unstable but correct

% F0QA = IDM(___)
if nargout <= 1
  F0 = [ F0 ; Qa ];
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
