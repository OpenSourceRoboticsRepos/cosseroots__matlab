classdef MonomialShapeFunction < fem.ShapeFunction
  %% MONOMIALSHAPEFUNCTION
  
  
  
  %% PUBLIC READ-ONLY PROPERTIES
  properties ( SetAccess = immutable )
    
    % Maximum degree of the monomial
    Degree
    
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
      obj.Order = d;
      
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
