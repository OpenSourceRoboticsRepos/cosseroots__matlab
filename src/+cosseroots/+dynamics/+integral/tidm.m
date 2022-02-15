function [F0Qa, jacF0Qa] = tidm(rod, g0, qe, eta0, qedot, eta0dot, qeddot, F1, options)%#codegen
%% TIDM 
%
% [F0QA, jacF0QA] = TIDM(ROD, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F1)
%
% [F0QA, jacF0QA] = TIDM(ROD, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F1, OPTIONS)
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
%   ETA0DOT             Description of argument ETA0DOT
%
%   QEDDOT              Description of argument QEDDOT
%
%   F1                  Description of argument F1
%
% Outputs:
%
%   F0                  Description of argument F0
%
%   QA                  Description of argument QA
%
% See also:
%   COSSEROOTS.DYNAMICS.INTEGRAL.IDM COSSEROOTS.DYNAMICS.IDM
%   COSSEROOTS.KINEMATICS.FORWARD COSSEROOTS.KINEMATICS.BACKWARD



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-14
% Changelog:
%   2022-02-14
%       * Add support to pass values of Jacobian after forward kinematics solver
%       along to backwards kinematics
%       * Replace homogeneous transformation matrices by their parameter vector.
%       This now makes use of `htp*` instead of `tform*` functions
%   2022-02-13
%       * Replace funciton `MERGESTRUCT` with `MERGESTRUCTS`
%   2022-02-11
%       * Initial release



%% Parse arguments

% TIDM(ROD, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F1)
% TIDM(ROD, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F1, OPTIONS)
narginchk(9, 9);

% [F0QA, JACF0QA] = TIDM(___)
nargoutchk(2, 2);



%% Algorithm

% Default options to algorithm
defaultopt = struct( ...
  'Sensitivity', true ...
);

% Merge user options
options = mergestructs(defaultopt, options);

% Forward integrate kinematic field from base (s = 0) to tip (s = 1) to obtain
% solution at distal end (s = 1)
[~, yf] = cosseroots.kinematics.integral.forward(rod, g0, qe, eta0, qedot, eta0dot, qeddot, [], options);
% Get state with Jacobian at end
y1      = reshape(transpose(yf(end,:)), 19, []);
% [Q1, r1, eta1, eta1dot, jy1] = unbundle(y1, 4, 3, 6, 6, -1);
% g1 = htp(Q1, r1);
% options.Jy1 = reshape(jy1, 4+3+6+6, []);
Q1 = y1(0 + [1,2,3,4],:);
r1 = y1(4 + [1,2,3],:);
g1 = htp(Q1, r1);
eta1 = y1(7 + [1,2,3,4,5,6],:);
eta1dot = y1(13 + [1,2,3,4,5,6],:);

% Backward integrate from tip (s = 1) to base (s = 0) to obtain external wrench 
% Note that s_0(1) == 1 and s_0(end) = 0
% [s_0, y_0] = cosseroots.kinematics.backward(...);
[~, yb] = cosseroots.kinematics.integral.backward(rod, g1, qe, eta1, qedot, eta1dot, qeddot, F1, options);
yb0      = transpose(yb(end,:));

nqe = rod.NQe;
% Number of coordinates of forward state
nyf = 4 + 3 + 6 + 6;
% Number of coordinates of backward state
ny  = nyf + 6 + nqe;
% Extract solution vector and jacobian from Y0
[y, jy] = unbundle(yb0, ny, -1);
jac = reshape(jy, ny, []);
% Remove Jacobian WRT LAMBDA and QA
jac(:,19 + (1:(6+nqe))) = [];

% Extract only the needed rows from the solution vector and Jacobian matrix
F0Qa    = -y((nyf+1):end);
jacF0Qa = -jac((nyf+1):end,:);


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
