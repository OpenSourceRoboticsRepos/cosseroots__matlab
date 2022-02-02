function varargout = backward(rod, g1, qe, eta1, qedot, eta1dot, qeddot, F1, options)%#codegen
%% BACKWARD 
%
% [S, Y] = BACKWARD(ROD, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT)
%
% [S, Y] = BACKWARD(ROD, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, F1)
%
% [S, Y] = BACKWARD(ROD, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, F1, OPTIONS)
%
% SOL = BACKWARD(___)
%
% Inputs:
%
%   ROD                 Description of argument ROD
%
%   G1                  Description of argument G1
%
%   QE                  Description of argument QE
%
%   ETA1                Description of argument ETA1
%
%   QEDOT               Description of argument QEDOT
%
%   ETA1DOT             Description of argument ETA1DOT
%
%   QEDDOT              Description of argument QEDDOT
%
%   F1                  Force on rod at S = 1 in local frame.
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
%   COSSEROOTS.KINEMATICS.SPECTRAL.FORWARD
%   COSSEROOTS.KINEMATICS.SPECTRAL.RECONSTRUCTION ODE45 ODESET



%% File information
% Author: Philipp Tempel <philipp.tempel@ls2n.fr>
% Date: 2022-02-02
% Changelog:
%   2022-02-02
%       * Replace argument `VARARGIN` by `OPTIONS` structure
%   2022-02-01
%       * Fix implementation of spectral integration method
%       * Unify function interface with `COSSEROOTS.KINEMATICS.INTEGRAL.BACKWARD`
%       * Set default number of nodes to 31
%       * Fix H1 documentation
%   2022-01-26
%       * Rename package to `COSSEROOTS`
%       * Replace `BOYER2021.CART2TFORM` by `CART2TFORM`
%       * Replace `BOYER2021.ADY` by `ADY`
%       * Remove output arguments `TE`, `YE`, and `IE`
%   2022-01-24
%       * Update syntax to match object's of class `BOYER2021.BODY.ROD`
%   2022-01-21
%       * Code cleanup
%   2022-01-20
%       * Use `BOYER2021.BASIS` for evaluation of the shape/basis function
%   2022-01-18
%       * Initial release



%% Parse arguments

% BACKWARD(ROD, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT)
% BACKWARD(ROD, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, F1)
% BACKWARD(ROD, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, F1, OPTIONS)
narginchk(7, 9);

% BACKWARD(___)
% SOL = BACKWARD(___)
% [T, Y] = BACKWARD(___)
% [T, Y, TE, YE, IE] = BACKWARD(___)
nargoutchk(0, 5);

% BACKWARD(ROD, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT)
% BACKWARD(ROD, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, [])
% BACKWARD(ROD, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, [], OPTIONS)
if nargin < 8 || isempty(F1)
  F1 = [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ];
end

% BACKWARD(ROD, G1, QE, ETA1, QEDOT, ETA1DOT, QEDDOT, F1)
if nargin < 9 || isempty(options)
  options = struct();
end

% SOL = BACKWARD(___)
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

% Number of elastic cordinates of rod
nqe = rod.NQe;

% Path coordinate that goes out
sout = flip(chebpts2(nn - 1, [ 1.0 , 0.0 ]), 2);

% Evaluate strains
[xi, xidot, xiddot] = cosseroots.kinematics.strains(rod, sout, qe, qedot, qeddot);

% Convert transformation of rode basis into rotation matrix and into position
[R1, r1] = tform2cart(g1);
Q1 = rotm2quat(R1);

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
  , [ 1.0 , 0.0 ] ...
  , Q1 ...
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
    b = L * permute( ...
        pagemult( ...
            quat2rotm(Q) ...
          , permute( ...
              G ...
            , [1, 3, 2] ...
          ) ...
        ) ...
      , [1, 3, 2] ...
    );
    
  end

% Spectral integration of positions
[~, r] = odespec( ...
    @(s) ode_r(rod, s) ...
  , [ 1.0 , 0.0 ] ...
  , r1 ...
  , options ...
);
r = transpose(r);

R = quat2rotm(Q);
gs = cart2tform(R, r);



%% Twist

  function [A, b] = ode_eta(rod, s)
    % Change of state
    A = L * -adxi;
    b = L * xidot;
    
  end

% Spectral integration of twists
[~, eta] = odespec( ...
  @(s) ode_eta(rod, s) ...
  , [ 1.0 , 0.0 ] ...
  , eta1 ...
  , options ...
);
eta = transpose(eta);
adeta = ady(eta);



%% Twist velocities

  function [A, b] = ode_etadot(rod, s)
    % Change of state
    A = L * -adxi;
    b = L * ( ...
        -permute( ...
            pagemult( ...
                adxidot ...
              , permute( ...
                  eta ...
                , [1, 3, 2] ...
              ) ...
            ) ...
          , [1, 3, 2] ...
        ) + ...
        + xiddot ...
      );
    
  end

% Spectral integration of twists
[~, etadot] = odespec( ...
  @(s) ode_etadot(rod, s) ...
  , [ 1.0 , 0.0 ] ...
  , eta1dot ...
  , options ...
);
etadot = transpose(etadot);



%% Lambda

  function [A, b] = ode_lambda(rod, s)
    % Change of state
    M = rod.MassMatrix;
    
    A = L * permute(adxi, [2, 1, 3]);
    b = L * ( ...
      M * etadot + ...
      - permute( ...
          pagemult( ...
              permute( ...
                  adeta ...
                , [2, 1, 3] ...
              ) ...
            , permute( ...
                M * eta ...
              , [1, 3, 2] ...
            ) ...
          ) ...
        , [1, 3, 2] ...
      ) + ...
      - cosseroots.forces.distributed(rod, sout, gs, eta) ...
    );
    
  end

% Spectral integration of twists
[~, lambda] = odespec( ...
  @(s) ode_lambda(rod, s) ...
  , [ 1.0 , 0.0 ] ...
  , F1(:) ...
  , options ...
);
lambda = transpose(lambda);



%% Generalized internal strains

  function [A, b] = ode_qa(rod, s)
    % Change of state
    A = L * zeros(nqe, nqe, nn);
    b = L * -permute( ...
        pagemult( ...
            permute( ...
                pagemult( ...
                    rod.B ...
                  , cosseroots.basis(rod, sout) ...
                ) ...
              , [2, 1, 3] ...
            ) ...
          , permute(lambda, [1, 3, 2]) ...
        ) ...
      , [1, 3, 2] ...
    );
    
  end
[~, qa] = odespec( ...
  @(s) ode_qa(rod, s) ...
  , [ 1.0 , 0.0 ] ...
  , zeros(nqe, 1) ...
  , options ...
);
qa = transpose(qa);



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
  , transpose(flip([ Q ; r ; eta ; etadot ; lambda ; qa ], 2)) ...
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
