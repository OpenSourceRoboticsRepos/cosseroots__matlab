classdef ( Abstract ) Problem < handle
  %% PROBLEM
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Problem()
      %% PROBLEM
      
      
      
      obj@handle();
      
    end
    
  end
  
  
  
  %% PROBLEM METHODS
  methods ( Abstract )
    
    x0 = setup(obj, rod, varargin)
    
    [r, jac] = residual(obj, x, rod, varargin)
    
    solout = teardown(obj, x, rod, varargin)
    
  end
  
end
