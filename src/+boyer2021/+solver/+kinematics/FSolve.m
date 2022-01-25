classdef FSolve < boyer2021.solver.kinematics.Kinematics
  %% FSOLVE
  
  
  
  %% SOLVER PARAMETERS
  properties
    
    Options optim.options.Fsolve
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = FSolve()
      %% FSOLVE
      
      
      
      obj@boyer2021.solver.kinematics.Kinematics();
      
      fopts = optimoptions('fsolve');
      fopts.Algorithm = 'levenberg-marquardt';
      fopts.Display = 'iter-detailed';
      fopts.FunctionTolerance = 1e-12;
      fopts.MaxIterations = 25;
      fopts.OptimalityTolerance = 1e-12;
      fopts.PlotFcn = { @optimplotfval , @optimplotx , @optimplotstepsize };
      fopts.StepTolerance = 1e-12;
      fopts.UseParallel = true;
      obj.Options = fopts;
      
    end
    
  end
  
  
  
  %% SOLVER METHODS
  methods
    
    function varargout = solve(obj, prblm, rod, x0, varargin)
      %% SOLVE
      
      
      
      % SOLVE(OBJ, PROBLEM, ROD)
      % SOLVE(OBJ, PROBLEM, ROD, [], ___)
      if nargin < 4 || isempty(x0)
        % Setup the problem
        x0 = setup(prblm, rod, varargin{:});
      end
      
      % Solve the problem
      [x, fval, exitflag, output, jacobian] = fsolve( ...
          @(xe) residual(prblm, xe, rod, varargin{:}) ...
        , x0 ...
        , optimoptions('fsolve', obj.Options) ...
      );
      
      % And post-process the problem
      solver_output = teardown(prblm, x, rod, varargin{:});
      solver_output = [ ...
          solver_output ...
        , fval ...
        , exitflag ...
        , output ...
        , full(jacobian) ...
      ];
      
      varargout = solver_output(1:nargout);
      
      
    end
    
  end
  
end
