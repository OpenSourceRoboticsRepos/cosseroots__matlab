function [u0, udot0, uddot0] = nwmrkprepare(g0, qe, eta0, qedot, eta0dot, qeddot, options)%#codegen
%% NWMRKPREPARE Calculate the initial state for Newmark-Beta integration
%
% [U0, UDOT0, UDDOT0] = NWMRKPREPARE(G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, OPTIONS)
% initializes initial values of Newmark-Beta integration scheme.
%
% Inputs:
%
%   G0                      7x1 homogeneous transformations of configuration of
%                           proximal cross section.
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
%   OPTIONS                 Options structure of parametrization of Newmark-Beta
%                         	integrator.
%
% Outputs:
%
%   U0                      (7+E)x1 vector of initial positions of Newmark-Beta
%                           integrator.
% 
%   UDOT0                   (6+E)x1 vector of intiial velocities of Newmark-Beta
%                           integrator.
% 
%   UDDOT0                  (6+E)x1 vector of intiial accelerations of
%                           Newmark-Beta integrator.



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-03-11
% Changelog:
%   2022-03-11
%       * Update H1 documentation
%       * Replace all occurences of `HTP*` with `TFORM*` to stay consistent with
%       MATLAB's robotics toolbox
%   2022-03-04
%       * Initial release



%% Parse arguments

% NWMRKPREPARE(G0, QE)
% NWMRKPREPARE(G0, QE, ETA0)
% NWMRKPREPARE(G0, QE, ETA0, QEDOT)
% NWMRKPREPARE(G0, QE, ETA0, QEDOT, ETA0DOT)
% NWMRKPREPARE(G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT)
% NWMRKPREPARE(G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, OPTIONS)
narginchk(2, 7);

% NWMRKPREPARE(___)
% U0 = NWMRKPREPARE(___)
% [U0, UDOT0] = NWMRKPREPARE(___)
% [U0, UDOT0, UDDOT0] = NWMRKPREPARE(___)
nargoutchk(0, 3);

% NWMRKPREPARE(G0, QE)
if nargin < 3 || isempty(eta0)
  eta0 = zeros(6, 1);
end

% NWMRKPREPARE(G0, QE, ETA0)
if nargin < 4 || isempty(qedot)
  qedot = 0 .* qe;
end

% NWMRKPREPARE(G0, QE, ETA0, QEDOT)
if nargin < 5 || isempty(eta0dot)
  eta0dot = zeros(6, 1);
end

% NWMRKPREPARE(G0, QE, ETA0, QEDOT, ETA0DOT)
if nargin < 6 || isempty(qeddot)
  qeddot = 0 .* qe;
end

% NWMRKPREPARE(G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT)
if nargin < 7 || isempty(options)
  options = struct();
end



%% Algorithm

% Extract quaternion and position from homogeneous transformation matrix
Q0 = tform2quat(g0);
r0 = tform2trans(g0);

% Initial positions
u0 = [ ...
  Q0 ; ... 
  r0 ; ...
  qe ; ...
];

% Initial velocities
udot0 = [ ...
  eta0 ; ...
  qedot ; ...
];

% Initial accelerations
uddot0 = [ ...
  eta0dot ; ...
  qeddot ; ...
];



end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
