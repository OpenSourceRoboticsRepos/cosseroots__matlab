classdef Poolnoodle < Rod
  %% POOLNOODLE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Poolnoodle(name, varargin)
      %% POOLNOODLE
      
      
      narginchk(1, Inf);
      
      obj@Rod(name);
      
      d = 0.07;
      r = d / 2;
      A = pi * r ^ 2;
      J = diag(pi / 4 * r ^ 4 * [ 2 ; 1 ; 1 ]);
      
      E = 0.001 * 1e9;
      G  = shearmodulus(E, 1 / 4);

      rho = 950;
      
      obj.AllowedStrain        = [ 1 , 1 , 1 , 0 , 0 , 0 ];
      obj.BasisFunction        = LegendrePolynomial(2);
      obj.Length               = 1.0;
      obj.ReferenceStrain      = [ 0.0 , 0.0 , 0.0 , 1.0 , 0.0 , 0.0 ];
      
      obj.HookeanMatrix        = blkdiag( ...
          diag([ G , E , E ]) .* J ...
        , diag([ E , G , G ]) .* A ...
      );
      obj.DampingMatrix        = 5 * 1e-3 * obj.HookeanMatrix;
      obj.SpatialInertiaMatrix = blkdiag( ...
          rho .* J ...
        , rho .* A .* eye(3, 3) ...'Rad
      );
      
      setProperties(obj, nargin, name, varargin{:}, 'Name');
      
    end
    
  end
  
end
