classdef ForwardKinematic < boyer2021.problem.Problem
  %% FORWARDKINEMATIC
  %
  % Define a forward kinematic problem i.e., find the state Y and distal
  % position g(1) for a given external wrench F11) for a given distal position
  % G(1).
  %
  % FORWARDKINEMATIC()
  %
  % FORWARDKINEMATIC(G0)
  %
  % Inputs:
  %
  %   G0                Description of argument G0.
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    G0 (4, 4) double
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = ForwardKinematic(g0)
      %% FORWARDKINEMATIC
      
      
      
      % FORWARDKINEMATIC()
      % FORWARDKINEMATIC(G0)
      narginchk(0, 1);
      % FORWARDKINEMATIC(___)
      % OBJ = FORWARDKINEMATIC(___)
      nargoutchk(0, 1);
      
      % FORWARDKINEMATIC()
      if nargin < 1 || isempty(g0)
        g0 = boyer2021.cart2tform();
      end
      
      obj@boyer2021.problem.Problem();
      
      obj.G0 = g0;
      
    end
    
  end
  
  
  
  %% PROBLEM METHODS
  methods
    
    function x0 = setup(obj, rod, F1)
      %% SETUP
      %
      % SETUP(OBJ, ROD, F1)
      
      
      
      % SETUP(OBJ, ROD, F1)
      narginchk(3, 3);
      % SETUP(___)
      % X0 = SETUP(___)
      nargoutchk(0, 1);
      
      % Initial state vector guess
      x0 = [ ...
        ... % Non-zero elastic deformation
        1e-6 * ( rand(rod.NQe, 1) - 0.5 ) ; ...
        ... % External force must not be guessed, can be taken as-is
        F1 ; ...
      ];
      
    end
    
    
    function [r, jac] = residual(obj, x, rod, F1)
      %% RESIDUAL
      %
      % RESIDUAL(OBJ, X, ROD, F1)
      
      
      
      % RESIDUAL(OBJ, X, ROD, F1)
      narginchk(4, 4);
      % RESIDUAL(___)
      % R = RESIDUAL(___)
      % [R, JAC] = RESIDUAL(___)
      nargoutchk(0, 2);
      
      % Split estimate vector into elastic coordinates and distal force
      [qex, F1x] = unbundle(x, rod.NQe, 6);
      
      % Parameter vector bundle
      p = bundle(obj.G0, F1);
      
      % Residual of statics and estimated force
      r = [ ...
        boyer2021.ode.statics.rhs(rod, 0, qex, p) ; ...
        F1x - F1 ; ...
      ];
      
      % [R, JAC] = RESIDUAL(OBJ, X)
      if nargout > 1
        jac = [];
      end
      
    end
    
    
    function solout = teardown(obj, x, rod, F1)
      %% TEARDOWN
      %
      % TEARDOWN(OBJ, X, ROD, F1)
      
      
      
      % TEARDOWN(OBJ, X, ROD, F1)
      narginchk(4, 4);
      % TEARDOWN(___)
      % Y = TEARDOWN(___)
      % [Y, G1] = TEARDOWN(___)
      nargoutchk(0, 2);
      
      % Split estimate vector into elastic coordinates and distal force
      [qe, ~] = unbundle(x, rod.NQe, 6);
      qedot  = 0 .* qe;
      qeddot = 0 .* qe;
      
      % Proximal rotation and position
      Q0 = quatunit();
      r0 = [ 0.0 ; 0.0 ; 0.0 ];
      g0 = boyer2021.cart2tform(quat2rotm(Q0), r0);
      
      % Proximal twists and velocities
      eta0    = [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ];
      eta0dot = [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ];
      
      % Convert elastic coordinates to a full state vector
      y = bundle(Q0, r0, qe, eta0, qedot, eta0dot, qeddot);
      
      % Reconstruct path to obtain G(1)
      sol = boyer2021.kinematics.reconstruction(rod, g0, qe);
      % Evaluate state at final position
      y1 = deval(sol, 1.0);
      % And turn into geometric transformation
      [Q1, r1] = unbundle(y1, 4, 3);
      g1 = boyer2021.cart2tform(quat2rotm(Q1), r1);
      
      % Set output parameters
      solout = {y, g1};
      
    end
    
  end
  
end
