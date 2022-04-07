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
  
  
  
  %% ABSTRACT METHODS
  methods ( Abstract )
    
    varargout = evaluate(obj, x, varargin);
      %% EVALUATE
    
  end
  
  
  
  %% CONVERSION
  methods
    
    function s = struct(obj)
      %% STRUCT

      
      
      s = struct();
      
    end
    
  end
  
end
