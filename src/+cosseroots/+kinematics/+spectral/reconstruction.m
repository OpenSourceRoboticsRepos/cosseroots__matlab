function varargout = reconstruction(rod, g0, qe, eta0, qedot, options)%#codegen
%% RECONSTRUCTION 
%
% [S, Y] = RECONSTRUCTION(ROD, G0, QE, ETA0, QEDOT)
%
% [S, Y] = RECONSTRUCTION(ROD, G0, QE, ETA0, QEDOT, OPTIONS)
%
% SOL = RECONSTRUCTION(___)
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
%   ODESPEC ODESET COSSEROOTS.KINEMATICS.SPECTRAL.BACKWARD
%   COSSEROOTS.KINEMATICS.SPECTRAL.FORWARD



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-03
% Changelog:
%   2022-02-03
%       * Fix H1 documentation
%   2022-02-02
%       * Replace argument `VARARGIN` by `OPTIONS` structure
%   2022-02-01
%       * Fix implementation of spectral integration method
%       * Unify function interface with
%       `COSSEROOTS.KINEMATICS.INTEGRAL.RECONSTRUCTION`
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

% RECONSTRUCTION(ROD, G0, QE, ETA0, QEDOT)
% RECONSTRUCTION(ROD, G0, QE, ETA0, QEDOT, OPTIONS)
narginchk(5, 6);

% RECONSTRUCTION(___)
% SOL = RECONSTRUCTION(___)
% [T, Y] = RECONSTRUCTION(___)
% [T, Y, TE, YE, IE] = RECONSTRUCTION(___)
nargoutchk(0, 5);

% RECONSTRUCTION(ROD, G0, QE, ETA0, QEDOT)
if nargin < 6 || isempty(options)
  options = struct();
end

% SOL = RECONSTRUCTION(___)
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
[xi, xidot] = cosseroots.kinematics.strains(rod, sout, qe, qedot);

% Convert transformation of rode basis into rotation matrix and into position
[R0, r0] = tform2cart(g0);
Q0 = rotm2quat(R0);

% Pre-calculate adjoint matrices of strains
adxi     = ady(xi);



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



%% Create output

sol = [];
if output_sol
  sol = struct();
  sol.solver = 'odespec';
  sol.extdata.odefun = {@ode_q, @ode_r, @ode_eta};
  sol.extdata.options = options;
  sol.extdata.varargin = {};

end

% Finalize result
solver_output = odespec_finalize( ...
    sout ...
  , transpose(flip([ Q ; r ; eta ], 2)) ...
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
