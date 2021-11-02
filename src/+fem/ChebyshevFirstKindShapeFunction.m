classdef ChebyshevFirstKindShapeFunction < fem.ShapeFunction
  %% CHEBYSHEVFIRSTKINDSHAPEFUNCTION
  
  
  
  %% PUBLIC READ-ONLY PROPERTIES
  properties ( SetAccess = immutable )
    
    % Degree of the monomial
    Degree
    
    Order
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = ChebyshevFirstKindShapeFunction(d)
      %% CHEBYSHEVFIRSTKINDSHAPEFUNCTION
      %
      % CHEBYSHEVFIRSTKINDSHAPEFUNCTION(D)
      
      
      
      obj = obj@fem.ShapeFunction();
      
      obj.Degree = d;
      obj.Order = d;
      
    end
    
  end
  
  
  
  %% EVALUATION METHODS
  methods
    
    function v = evaluate(obj, x, t)
      %% EVALUATE
      %
      % V = EVALUATE(OBJ, X)
      %
      % V = EVALUATE(OBJ, X, T)
      
      
      
      % Default interval boundaries
      if nargin < 3 || isempty(t)
        t = [ -1 , 1 ];
        
      end
      
      d = obj.Degree;
      
      % Interval boundaries
      b = t(end);
      a = t(1);
      
      % Shift given coordinates to lie in [-1, 1] interval
      x = ( 2 .* x - (a + b) ) ./ (b - a);
      
      szx = size(x);
      
      x = x(:);
      T = zeros(numel(x), d + 1);
      T(:,0+1) = ones(szx);
      T(:,1+1) = x;
      
      for id = 2:d
        T(:,id + 1) = 2 .* x .* T(:,id) - T(:,id-1);
      end
      
      v = permute(T, [2, 1]);
      
    end
    
  end
  
end
