classdef ( Abstract ) ShapeFunction < handle
  %% SHAPEFUNCTION Generic class for any FEM shape function
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = ShapeFunction()
      %% SHAPEFUNCTION
      
      
      
      narginchk(0, 0);
      nargoutchk(0, 1);
      
      obj@handle();
      
    end
    
  end
  
  
  
  %% EVALUATION METHODS
  methods
    
    function y = evaluate(obj, x, varargin)
      %% EVALUATE
      
      
      
      y = zeros(1, 0);
      
    end
    
  end
  
  
  
  %% CONVERSION
  methods
    
    function s = struct(obj)
      %% STRUCT

      
      
      s = struct();
      
    end
    
  end
  
end
