classdef ( Abstract, Hidden ) Solver < smms.internal.Algorithm
  %% SOLVER
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Access = protected )
    
    % Simulator engine
    Simulator
    
    % SMMS tree object
    Tree
    
    % Environment
    Environment
    
  end
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Fixed step size of simulator
    StepSize (1, 1) double {mustBeNonnegative,mustBeReal} = 50 * 1e-3
    
  end
  
  
  
  %% CONCRETE IMPLEMENTATION METHODS
  methods ( Access = protected )
    
    function setupImpl(obj, varargin)
      %% SETUPIMPL
      
      
      obj.Simulator = SimulationEngine.instance();
      obj.Tree        = obj.Simulator.Tree;
      obj.StepSize    = obj.Simulator.StepSize;
      
    end
    
  end
  
end
