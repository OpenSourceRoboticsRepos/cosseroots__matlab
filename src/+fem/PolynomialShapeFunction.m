classdef ( Abstract ) PolynomialShapeFunction < fem.ShapeFunction
  %% POLYNOMIALSHAPEFUNCTION Generic class for polynomial shape functions
  
  
  
  %% PUBLIC READ-ONLY PROPERTIES
  properties ( SetAccess = immutable )
    
    Degree (1, 1) double
    
    Order (1, 1) double
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = PolynomialShapeFunction(d)
      %% POLYNOMIALSHAPEFUNCTION
      
      
      
      obj@fem.ShapeFunction();
      
      narginchk(1, 1);
      nargoutchk(0, 1);
      
      obj.Degree = d;
      obj.Order  = obj.Degree + 1;
      obj.DegreesOfFreedom = obj.Order;
      
    end
    
  end
  
  
  
  %% ABSTRACT METHODS
  methods ( Abstract )
    
    c = coeffs(obj);
      %% COEFFS Evaluate coefficients of polynomial in ascending power order
      %
      % C = COEFFS(OBJ)
    
  end
  
  
  
  %% CONVERSION
  methods
    
    function s = struct(obj)
      %% STRUCT
      
      
      so = struct();
      so.Degree = obj.Degree;
      so.Order  = obj.Order;
      
      s = mergestructs(so, struct@fem.ShapeFunction(obj));
      
    end
    
  end
  
end
