classdef GegenbauerShapeFunction < fem.ShapeFunction
  %% GEGENBAUERSHAPEFUNCTION
  
  
  
  %% PUBLIC READ-ONLY PROPERTIES
  properties ( SetAccess = immutable )
    
    % Degree of the monomial
    Degree
    
    Order
    
    % Alpha parameter
    Alpha
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = GegenbauerShapeFunction(d, a)
      %% GEGENBAUERSHAPEFUNCTION
      %
      % GEGENBAUERSHAPEFUNCTION(D)
      %
      % GEGENBAUERSHAPEFUNCTION(D, A)
      
      
      
      if nargin < 2 || isempty(a)
        a = 1;
      end
      
      obj = obj@fem.ShapeFunction();
      
      obj.Degree = d;
      obj.Order = d;
      obj.Alpha = a;
      
    end
    
  end
  
  
  
  %% EVALUATION METHODS
  methods
    
    function v = evaluate(obj, x, ab)
      %% EVALUATE
      %
      % V = EVALUATE(OBJ, X)
      %
      % V = EVALUATE(OBJ, X, AB)
      
      
      
      % Default interval boundaries
      if nargin < 3 || isempty(ab)
        ab = [ -1 , 1 ];
        
      end
      
      d = obj.Degree;
      alph = obj.Alpha;
      
      % Interval boundaries
      a = ab(1);
      b = ab(end);
      
      % Ensure X is a column vector for faster memory allocations
      x = x(:);
      nx = numel(x);
      
      % Shift given coordinates to lie in [-1, 1] interval
      x = ( 2 .* x - ( b + a ) ) ./ ( b - a );
      
      C = zeros(nx, d + 1);
      C(:,0+1) = ones(nx, 1);
      C(:,1+1) = 2 * alph .* x;
      
      % Recurrence relation for higher polynomials
      for n = 2:d
        C(:,n+1) = ( 2 .* x .* (n + alph - 1) .* C(:,n) - (n + 2 * alph - 2) .* C(:,n-1) ) ./ n;
%         C(:,n) = ( 2 .* x .* (n + a - 1) .* C(:,n-1) - (n + 2 * a - 2) .* C(:,n-2) ) ./ n;
      end
      
      % Select only the valid parts of the polynomial coefficients i.e., only
      % those up until and including the polynomial degree 
      v = permute(C(:,1 + (0:obj.Degree)), [2, 1]);
      
    end
    
    
    function c = coeffs(obj)
      %% COEFFS Evaluate coefficients of polynomial in ascending power order
      %
      % C = COEFFS(OBJ)
      
      
      c = [ ...
        [ +1      0 ,     0 ,     0 ,      0 ,      0 ,      0 ,      0 ,       0 ,     0 ,      0 ] ; ...
        [  0 ,   +1 ,     0 ,     0 ,      0 ,      0 ,      0 ,      0 ,       0 ,     0 ,      0 ] ; ...
        [ -1 ,    0 ,    +2 ,     0 ,      0 ,      0 ,      0 ,      0 ,       0 ,     0 ,      0 ] ; ...
        [  0 ,   -3 ,     0 ,    +4 ,      0 ,      0 ,      0 ,      0 ,       0 ,     0 ,      0 ] ; ...
        [ +1 ,    0,     -8 ,     0 ,     +8 ,      0 ,      0 ,      0 ,       0 ,     0 ,      0 ] ; ...
        [  0 ,   +5 ,     0 ,   -20 ,      0 ,    +16 ,      0 ,      0 ,       0 ,     0 ,      0 ] ; ...
        [ -1 ,    0 ,   +18 ,     0 ,    -48 ,      0 ,    +32 ,      0 ,       0 ,     0 ,      0 ] ; ...
        [  0 ,   -7 ,     0 ,   +56 ,      0 ,   -112 ,      0 ,    +64 ,       0 ,     0 ,      0 ] ; ...
        [ +1 ,    0 ,   -32 ,     0 ,   +160 ,      0 ,   -256 ,      0 ,    +128 ,     0 ,      0 ] ; ...
        [  0 ,   +9 ,     0 ,  -120 ,      0 ,   +432 ,      0 ,   -576 ,       0 ,   256 ,      0 ] ; ...
        [ -1,     0 ,   +50 ,     0 ,   -400 ,      0 ,  +1120 ,      0 ,   -1280 ,     0 ,   +512 ] ; ...
      ];
      
      c = c(obj.Degree + 1,1 + (0:obj.Degree));
      
    end
    
  end
  
end
