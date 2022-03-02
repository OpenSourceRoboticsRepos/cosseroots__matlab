classdef ( Abstract ) PolynomialShapeFunction < handle
  %% POLYNOMIALSHAPEFUNCTION Generic class for polynomial shape functions
  
  
  
  %% PUBLIC READ-ONLY PROPERTIES
  properties ( SetAccess = immutable )
    
    Degree
    
    Order
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = PolynomialShapeFunction(d)
      %% POLYNOMIALSHAPEFUNCTION
      
      
      
      obj@handle();
      
      narginchk(1, 1);
      nargoutchk(0, 1);
      
      obj.Degree = d;
      obj.Order = obj.Degree + 1;
      
    end
    
  end
  
  
  
  %% ABSTRACT METHODS
  methods ( Abstract )
    
    c = coeffs(obj);
      %% COEFFS Evaluate coefficients of polynomial in ascending power order
      %
      % C = COEFFS(OBJ)
    
  end
  
end
