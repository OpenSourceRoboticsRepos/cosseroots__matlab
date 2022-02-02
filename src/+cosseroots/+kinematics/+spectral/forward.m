function varargout = forward(rod, g0, qe, eta0, qedot, eta0dot, qeddot, F0, options)%#codegen
%% FORWARD 
%
% [S, Y] = FORWARD(ROD, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT)
%
% [S, Y] = FORWARD(ROD, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F0)
%
% [S, Y] = FORWARD(ROD, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F0, OPTIONS)
%
% SOL = FORWARD(___)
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
%   F0                  Force on rod at S = 0 in local frame.
%
%   OPTIONS             Options structure for the underlying kinematics solver
%                       algorithm. In case of an `INTEGRAL` solver, the options
%                       structure must be valid ODE solver options. In case of a
%                       `SPECTRAL` solver, the options structure must match the
%                       options provided by ODESPEC.
%
% Outputs:
%
%   S                   Description of argument S
%
%   Y                   Description of argument Y
%
%   SOL                 Description of argument SOL
%
% See also:
%   COSSEROOTS.KINEMATICS.SPECTRAL.BACKWARD
%   COSSEROOTS.KINEMATICS.SPECTRAL.RECONSTRUCTION ODESPEC ODESET



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-02
% Changelog:
%   2022-02-02
%       * Replace argument `VARARGIN` by `OPTIONS` structure
%   2022-02-01
%       * Fix implementation of spectral integration method
%       * Unify function interface with `COSSEROOTS.KINEMATICS.INTEGRAL.FORWARD`
%       * Set default number of nodes to 31
%       * Fix H1 documentation
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%       * Replace `BOYER2021.ADY` by `ADY`
%       * Make function name in declaration fit function name from file
%       * Fix H1 documentation and inline comments
%       * Remove output arguments `TE`, `YE`, and `IE`
%   2022-01-24
%       * Update syntax to match object's of class `BOYER2021.BODY.ROD`
%   2022-01-21
%       * Code cleanup
%   2022-01-18
%       * Initial release



%% Parse arguments

% FORWARD(ROD, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT)
% FORWARD(ROD, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F0)
% FORWARD(ROD, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F0, OPTIONS)
narginchk(7, Inf);

% FORWARD(___)
% SOL = FORWARD(___)
% [T, Y] = FORWARD(___)
% [T, Y, TE, YE, IE] = FORWARD(___)
nargoutchk(0, 5);

% FORWARD(ROD, GO, QE, ETA0, QEDOT, ETA0DOT, QEDDOT)
% FORWARD(ROD, GO, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, [])
% FORWARD(ROD, GO, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, [], OPTIONS)
if nargin < 8 || isempty(F0)
  F0 = [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ];
end

% FORWARD(ROD, G0, QE, ETA0, QEDOT, ETA0DOT, QEDDOT, F0)
if nargin < 9 || isempty(options)
  options = struct();
end

% SOL = FORWARD(___)
output_sol = nargout <= 1;



%% Algorithm

% Rod length for scaling of ODE
L = rod.Length;

% Options for spectral integration
options = mergestructs( ...
    struct( ...
      'Nodes', 31 ...
    ) ...
  , options ...
);

% Number of nodes
nn = options.Nodes;

% Path coordinate that goes out
sout = flip(chebpts2(nn - 1, [ 0.0 , 1.0 ]), 2);

% Evaluate strains
[xi, xidot, xiddot] = cosseroots.kinematics.strains(rod, sout, qe, qedot, qeddot);

% Convert transformation of rode basis into rotation matrix and into position
[R0, r0] = tform2cart(g0);
Q0 = rotm2quat(R0);

% Pre-calculate adjoint matrices of strains
adxi     = ady(xi);
adxidot  = ady(xidot);



%% Quaternion

  function [A, b] = ode_q(rod, s)
    % Split strains into angular and linear strains
    K = xi([1,2,3],:);
%     G = xi([4,5,6],:);

    % Build matrices of quaternion ODE
    [~, A_q] = quatmat([zeros(1, nn) ; K]);
    A = L * 1.0 / 2.0 * A_q;
    b = L * zeros(4, nn);
    
  end

% Spectral integration of quaternions
[~, Q] = odespec( ...
    @(s) ode_q(rod, s) ...
  , [ 0.0 , 1.0 ] ...
  , Q0 ...
  , options ...
);
Q = transpose(Q);



%% Position

  function [A, b] = ode_r(rod, s)
    % Split strains into angular and linear strains
%     K = xi([1,2,3],:);
    G = xi([4,5,6],:);
    
    % Build matrices of quaternion ODE
    A = L * zeros(3, 3, nn);
    b = L * permute(pagemult(quat2rotm(Q), permute(G, [1, 3, 2])), [1, 3, 2]);
    
  end

% Spectral integration of positions
[~, r] = odespec( ...
    @(s) ode_r(rod, s) ...
  , [ 0.0 , 1.0 ] ...
  , r0 ...
  , options ...
);
r = transpose(r);



%% Twist

  function [A, b] = ode_eta(rod, s)
    % Change of state
    A = L * -adxi;
    b = L * xidot;
    
  end

% Spectral integration of twists
[~, eta] = odespec( ...
  @(s) ode_eta(rod, s) ...
  , [ 0.0 , 1.0 ] ...
  , eta0 ...
  , options ...
);
eta = transpose(eta);



%% Twist velocities

  function [A, b] = ode_etadot(rod, s)
    % Change of state
    A = L * -adxi;
    b = L * ( ...
        -permute(pagemult(adxidot, permute(eta, [1, 3, 2])), [1, 3, 2]) + ...
          + xiddot ...
        );
    
  end

% Spectral integration of twists
[~, etadot] = odespec( ...
  @(s) ode_etadot(rod, s) ...
  , [ 0.0 , 1.0 ] ...
  , eta0dot ...
  , options ...
);
etadot = transpose(etadot);



%% Create output

sol = [];
if output_sol
  sol = struct();
  sol.solver = 'odespec';
  sol.extdata.odefun = {@ode_q, @ode_r, @ode_eta, @ode_etadot};
  sol.extdata.options = options;
  sol.extdata.varargin = varargin;

end

% Finalize result
solver_output = odespec_finalize( ...
    sout ...
  , transpose(flip([ Q ; r ; eta ; etadot ], 2)) ...
  , sol ...
);

% Assign outputs
if nargout > 0
  varargout = solver_output;
end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
