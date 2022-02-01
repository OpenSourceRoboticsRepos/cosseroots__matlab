function varargout = forward(rod, p, x0, varargin)
%% FORWARD
%
% Inputs:
%
%   ROD                     Description of argument ROD
%
%   P                       Description of argument P
% 
%   X0                      Description of argument X0
% 
%   VARARGIN                Description of argument VARARGIN
%
% Outputs:
%
%   VARARGOUT               Description of argument VARARGOUT



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-01-26
% Changelog:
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

% FORWARD(ROD, X0)
% FORWARD(___, Name, Value)
narginchk(2, Inf);

% FORWARD(___)
% SOL = FORWARD(___)
% [T, Y] = FORWARD(___)
nargoutchk(0, 2);



%% Algorithm

% Rod length for scaling of ODE
L = rod.Length;

% Options for spectral integration
opts = mergestructs( ...
    struct( ...
      'Nodes', 25 ...
    ) ...
  , struct(varargin{:}) ...
);

% Number of nodes
nn = opts.Nodes;

% Span of forward integration
s = chebpts2(nn - 1, [ 0.0 , 1.0 ]);

% Number of generalized coordinates to extract QE, QEDOT, QEDDOT from X
nqe = rod.NQe;

% Split ODE parameters into separate variables
[~, qe, qedot, qeddot] = unbundle(p, [6, 6], nqe, nqe, nqe);

% Extract initial rotation and initial position from initial state
[Q0, r0, eta0] = unbundle(x0, 4, 3, 6);

% Path coordinate that goes out
sout = chebpts2(nn - 1, [ 0.0 , 1.0 ]);



%% Quaternion

  function [A, b] = ode_q(rod, s)
    % Evaluate strains along nodes
    xi = cosseroots.kinematics.strains(rod, s, qe);

    % Split strains into angular and linear strains
    K = xi([1,2,3],:);
%     G = xi([4,5,6],:);

    % Build matrices of quaternion ODE
    [~, A_q] = quatmat([zeros(1, numel(s)) ; K]);
    A = L * 1.0 / 2.0 * A_q;
    b = L * zeros(4, nn);
    
  end

% Spectral integration of quaternions
sol_q = odespec( ...
    @(t) ode_q(rod, t) ...
  , [ 0.0 , 1.0 ] ...
  , Q0 ...
  , opts ...
);



%% Position

  function [A, b] = ode_r(rod, s)
    % Evaluate strains along nodes
    xi = cosseroots.kinematics.strains(rod, s, qe);
    
    % Split strains into angular and linear strains
%     K = xi([1,2,3],:);
    G = xi([4,5,6],:);
    
    % Evaluate quaternion at node point
    Qs = deval(sol_q, s);
    
    % Build matrices of quaternion ODE
    A = L * zeros(3, 3, numel(s));
    b = L * permute(pagemult(quat2rotm(Qs), permute(G, [1, 3, 2])), [1, 3, 2]);
    
  end

% Spectral integration of positions
sol_r = odespec( ...
    @(t) ode_r(rod, t) ...
  , [ 0.0 , 1.0 ] ...
  , r0 ...
  , opts ...
);



%% Twist

  function [A, b] = ode_eta(rod, s)
    % Calculate strains from generalized coordinates at current path coordinate
    [xi, xidot] = cosseroots.kinematics.strains(rod, s, qe, qedot);
    
    % Pre-calculate adjoint matrices
    adxi = ady(xi);
    
    % Change of state
    A = -adxi;
    b = xidot;
    
  end

% Spectral integration of twists
sol_eta = odespec( ...
  @(t) ode_eta(rod, t) ...
  , [ 0.0 , 1.0 ] ...
  , eta0 ...
  , opts ...
);



%% Twist velocities

  function [A, b] = ode_etadot(rod, s)
    % Calculate strains from generalized coordinates at current path coordinate
    [xi, xidot, xiddot] = cosseroots.kinematics.strains(rod, s, qe, qedot, qeddot);
    
    % Evaluate twist
    etas = deval(sol_eta, s);
    
    % Pre-calculate adjoint matrices
    adxi    = ady(xi);
    adxidot = ady(xidot);
    
    % Change of state
    A = -adxi;
    b = -adxidot * etas + xiddot;
    
  end

% Spectral integration of twists
sol_etadot = odespec( ...
  @(t) ode_etadot(rod, t) ...
  , [ 0.0 , 1.0 ] ...
  , eta0 ...
  , opts ...
);



%% Full state vector

sol = [];

output_sol = nargout == 1;

if output_sol
  sol = struct();
  sol.solver = 'odespec';
  sol.x = sol_q.x;
  sol.y = [ sol_q.y ; sol_r.y ; sol_eta.y ; sol_etadot.y ];
  
  varargout = {sol};
  
else
  % Build state vector of spectral result
  y = [ deval(sol_q, sout) ; deval(sol_r, sout) ];

  % Assign output quantities
  varargout{1} = sout;
  varargout{2} = y;

end


end

%------------- END OF CODE --------------
% Please send suggestions for improvement of this file to the original author as
% can be found in the header. Your contribution towards improving this function
% will be acknowledged in the "Changelog" section of the header.
