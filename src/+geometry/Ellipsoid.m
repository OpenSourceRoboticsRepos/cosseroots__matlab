classdef Ellipsoid < geometry.SpatialGeometry
  %% ELLIPSOID
  %
  % ELLIPSOID(RADIUS)
  
  
  
  %% PUBLIC PROPERTIES
  properties ( SetAccess = immutable )
    
    Radius (1,3) double = [ 1.0 , 1.0 , 1.0 ];
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = Ellipsoid(major, minor1, minor2)
      %% ELLIPSOID
      
      
      
      obj@geometry.SpatialGeometry();
      
      obj.Radius = [ major , minor1 , minor2 ];
      
    end
    
  end
  
  
  
  %% STATIC CONSTRUCTORS
  methods ( Static )
    
    function obj = unit()
      %% UNIT
      
      
      
      obj = geometry.Ellipsoid(1.0, 1.0, 1.0);
      
    end
    
    
    function obj = sphere(radius)
      %% SPHERE
      
      
      
      % SPHERE()
      % SPHERE(RADIUS)
      narginchk(0, 1);
      
      % SPHERE(___)
      % OBJ = SPHERE(___)
      nargoutchk(0, 1);
      
      % SPHERE()
      if nargin < 1 || isempty(radius)
        radius = 1.0;
      end
      
      obj = geometry.Ellipsoid(radius, radius, radius);
      
    end
    
  end
  
  
  
  %% INTERNAL METHODS
  methods ( Access = protected )
    
    function it = make_inertia_tensor(obj)
      %% MAKE_INERTIA_TENSOR
      
      
      
      r = obj.Radius;
      a = r(1);
      b = r(2);
      c = r(3);
      
      aa = a * a;
      bb = b * b;
      cc = c * c;
      
      it = 1 / 5 * diag([ bb + cc , aa + cc , aa + bb ]);
      
    end
    
  end
  
end
