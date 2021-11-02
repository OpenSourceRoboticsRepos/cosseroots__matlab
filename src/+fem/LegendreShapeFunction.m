classdef LegendreShapeFunction < fem.ShapeFunction
  %% LEGENDRESHAPEFUNCTION
  
  
  
  %% PUBLIC READ-ONLY PROPERTIES
  properties ( SetAccess = immutable )
    
    % Degree of the monomial
    Degree
    
    Order
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = LegendreShapeFunction(d)
      %% LEGENDRESHAPEFUNCTION
      %
      % LEGENDRESHAPEFUNCTION(D)
      
      
      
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
      
      x = x(:);
      nx = numel(x);
      
      % Shift given coordinates to lie in [-1, 1] interval
      t = ( 2 .* x - ( b + a ) ) ./ ( b - a );
      
      P = zeros(nx, d + 1);
      P(:,0+1) = ones(nx, 1);
      P(:,1+1) = t;
      
      for k = 2:d
% %         P(:,id + 1) = ( (2 * id + 1) .* x .* P(:,id) - id .* P(:,id - 1) ) ./ ( id + 1 ) ;
        P(:,k + 1) = ( (2 * k - 1) .* t .* P(:,k) - (k - 1) .* P(:,k - 1) ) ./ k;
      end
      
%       for n = 1:d
%         P(:,n + 1) = ( ( 2 .* n + 1) .* x .* P(:,n) - n .* P(:,n - 1) ) ./ (n + 1);
%       end
      
%       for n = 3:(d + 1)
% %         P(:,n) = ( (2 * n - 1) .* x .* P(:,n - 1) - (n - 1) .* P(:,n - 2) ) ./ (n - 1);
% %         P(:,n + 1) = ( ( 2 .* n + 1) .* x .* P(:,n) - n .* P(:,n - 1) ) ./ (n + 1);
%       end
      
      P = P(:,1:(obj.Degree + 1));
      v = permute(P, [2, 1]);
      
    end
    
  end
  
end
