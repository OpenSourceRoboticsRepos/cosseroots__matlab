classdef ( Abstract ) Solver < handle
  %% SOLVER
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = Solver()
      %% SOLVER
      
      
      
      obj@handle();
      
    end
    
  end
  
  
  
  %% ABSTRACT METHODS
  methods ( Abstract )
    
    varargout = solve(obj, prblm, varargin)
    
  end
  
end
