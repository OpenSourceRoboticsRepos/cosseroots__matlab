classdef MonomialShapeFunction < fem.ShapeFunction
  %% MONOMIALSHAPEFUNCTION
  
  
  
  %% PUBLIC READ-ONLY PROPERTIES
  properties ( SetAccess = immutable )
    
    % Degree of monomial
    Degree
    
    % Order of monomial, per definition equals to `DEGREE + 1`
    Order
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = MonomialShapeFunction(d)
      %% MONOMIALSHAPEFUNCTION
      %
      % MONOMIALSHAPEFUNCTION(D)
      
      
      
      obj = obj@fem.ShapeFunction();
      
      obj.Degree = d;
      obj.Order = d + 1;
      
    end
    
  end
  
  
  
  %% EVALUATION METHODS
  methods
    
    function v = evaluate(obj, x, varargin)
      %% EVALUATE
      %
      % V = EVALUATE(OBJ, X)
      
      
      d = 0:obj.Degree;
      
      v = x .^ ( d(:) );
      
    end
    
  end
  
end
