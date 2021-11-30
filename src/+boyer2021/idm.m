function [F0, Qa] = idm(rod, g0, q, eta0, qdot, eta0dot, qddot, F1)%#codegen
%% IDM 
%
% F0Qa = IDM(ROD, G0, Q, ETA0, QDOT, ETA0DOT, QDDOT)
%
% F0Qa = IDM(ROD, G0, Q, ETA0, QDOT, ETA0DOT, QDDOT, F1)
%
% [F0, Qa] = IDM(___)
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   G0                  Description of argument G0
%
%   Q                   Description of argument Q
%
%   ETA0                Description of argument ETA0
%
%   QDOT                Description of argument QDOT
%
%   ETA0DOT             Description of argument ETA0DOT
%
%   QDDOT               Description of argument QDDOT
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
% Date: 2021-11-30
% Changelog:
%   2021-11-30
%       * Update to new order of arguments
%   2021-10-07
%       * Initial release



%% Do your code magic here

% IDM(ROD, G0, Q, ETA0, QDOT, ETA0DOT, QDDOT)
% IDM(ROD, G0, Q, ETA0, QDOT, ETA0DOT, QDDOT, F1)
narginchk(7, 8);

% IDM(___)
% F0QA = IDM(___)
% [F0, QA] = IDM(___)
nargoutchk(0, 2);

% IDM(ROD, G0, Q, ETA0, QDOT, ETA0DOT, QDDOT)
if nargin < 8 || isempty(F1)
  F1 = [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ];
end

% Number of generalized coordinates
nq = rod.NQ;

% Split initial configuration into rotation (as quaternion) and position
[Q0, r0] = unbundle(g0, 4, 3);

% Forward integrate kinematic field from base (s = 0) to tip (s = 1) to obtain
% solution at distal end (s = 1)
[~, y_1] = boyer2021.kinematics.forward(rod, Q0, r0, q, eta0, qdot, eta0dot, qddot);
y_1     = transpose(y_1(end,:));
[Q1, r1, eta1, eta1dot] = unbundle(y_1, 4, 3, 6, 6);
% Q1      = y_1( 0 + [1,2,3,4]);
% r1      = y_1( 4 + [1,2,3]);
% eta1    = y_1( 7 + [1,2,3,4,5,6]);
% eta1dot = y_1(13 + [1,2,3,4,5,6]);

% Backward integrate from tip (s = 1) to base (s = 0) to obtain external wrench 
[~, y_0] = boyer2021.kinematics.backward(rod, Q1, r1, q, eta1, qdot, eta1dot, qddot, F1);
y_0     = transpose(y_0(end,:));

% Evaluate root wrench and generalized internal forces
% Y_0 = [ Q0(4x1) , R0(3x1) , ETA0(6x1) , ETA0DOT(6x1) , F0(6x1) , QA(Nx1) ]
% F0 = -y_0( ( idx0 + ([1,2,3,4,5,6]) ) );
% Qa = +y_0( ( idx0 + 6 + 1 ):end );
[~, F0, Qa] = unbundle(y_0, 4 + 3 + 6 + 6, 6, nq);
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
