classdef InverseKinematic < boyer2021.problem.Problem
  %% INVERSEKINEMATIC
  %
  % Define an inverse kinematic problem i.e., find the state Y and external
  % force F(1) for a given distal position G(1).
  %
  % INVERSEKINEMATIC()
  %
  % INVERSEKINEMATIC(G0)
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
    
    function obj = InverseKinematic(g0)
      %% INVERSEKINEMATIC
      
      
      
      % INVERSEKINEMATIC()
      % INVERSEKINEMATIC(G0)
      narginchk(0, 1);
      % INVERSEKINEMATIC(___)
      % OBJ = INVERSEKINEMATIC(___)
      nargoutchk(0, 1);
      
      % INVERSEKINEMATIC()
      if nargin < 1 || isempty(g0)
        g0 = boyer2021.cart2tform();
      end
      
      obj@boyer2021.problem.Problem();
      
      obj.G0 = g0;
      
    end
    
  end
  
  
  
  %% PROBLEM METHODS
  methods
    
    function x0 = setup(obj, rod, g1)
      %% SETUP
      %
      % SETUP(OBJ, ROD, G1)
      
      
      
      % SETUP(OBJ, ROD, G1)
      narginchk(3, 3);
      % SETUP(___)
      % X0 = SETUP(___)
      nargoutchk(0, 1);
      
      % Convert final pose transformation into linear and angular values to
      % reconstruct a guess from the non-zero values (positive or negative
      % forces/moments).
      [R1, r1] = boyer2021.tform2cart(g1);
      Q1 = rotm2quat(R1);
      W1 = Q1([2,3,4]);
      
      % Initial state vector guess
      x0 = [ ...
        ... % Non-zero elastic deformation
        1e-9 * ( rand(rod.NQe, 1) - 0.5 ) ; ...
        ... % Angular deflection converted into signed moments about respective axis
        1e-6 * ( rand(3, 1) .* sign(W1) ) ; ...
        ... % Linear deflection converted into signed forces along respective axis
        1e-6 * ( rand(3, 1) .* sign(r1) ) ; ...
      ];
      
    end
    
    
    function [r, jac] = residual(obj, x, rod, g1)
      %% RESIDUAL
      %
      % RESIDUAL(OBJ, X, ROD, G1)
      
      
      
      % RESIDUAL(OBJ, X, ROD, G1)
      narginchk(4, 4);
      % RESIDUAL(___)
      % R = RESIDUAL(___)
      % [R, JAC] = RESIDUAL(___)
      nargoutchk(0, 2);
      
      % Split estimate vector into elastic coordinates and distal force
      [qex, F1x] = unbundle(x, rod.NQe, 6);
      
      % Reconstruct path in order to obtain distal point
      [~, y] = boyer2021.kinematics.reconstruction(rod, obj.G0, qex);
      y1 = transpose(y(end,:));
      [Q1, r1] = unbundle(y1, 4, 3);
      R1 = quat2rotm(Q1);
      
      % Split distal transformation into rotation and position
      [R1x, r1x] = boyer2021.tform2cart(g1);
      
      % Parameter vector bundle
      p = bundle(obj.G0, F1x);
      
      % Residual of statics and estimated force
      r = [ ...
        boyer2021.ode.statics.rhs(rod, 0, qex, p) ; ...
        skew2vec(transpose(R1x) * R1 - transpose(R1) * R1x) ; ...
        r1 - r1x ; ...
      ];
      
      % [R, JAC] = RESIDUAL(OBJ, X)
      if nargout > 1
        jac = [];
      end
      
    end
    
    
    function solout = teardown(obj, x, rod, g1)
      %% TEARDOWN
      %
      % TEARDOWN(OBJ, X, ROD, G1)
      
      
      
      % TEARDOWN(OBJ, X, ROD, G1)
      narginchk(4, 4);
      % TEARDOWN(___)
      % Y = TEARDOWN(___)
      % [Y, G1] = TEARDOWN(___)
      nargoutchk(0, 2);
      
      % Split estimate vector into elastic coordinates and distal force
      [qe, F1] = unbundle(x, rod.NQe, 6);
      qedot  = 0 .* qe;
      qeddot = 0 .* qe;
      
      % Proximal rotation and position
      Q0 = quatunit();
      r0 = [ 0.0 ; 0.0 ; 0.0 ];
      
      % Proximal twists and velocities
      eta0    = [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ];
      eta0dot = [ 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ; 0.0 ];
      
      % Convert elastic coordinates to a full state vector
      y = bundle(Q0, r0, qe, eta0, qedot, eta0dot, qeddot);
      
      % Set output parameters
      solout = {y, F1};
      
    end
    
  end
  
end
