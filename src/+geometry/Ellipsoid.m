classdef Ellipsoid < geometry.Geometry ...
    & geometry.SpatialGeometry
  %% ELLIPSOID
  %
  % ELLIPSOID(RADIUS)
  
  
  
  %% DEPENDENT READ-ONLY RADIUS
  properties ( Dependent , SetAccess = protected )
    
    MajorRadius (1, 1) double
    
    MinorRadius (1, 2) double
    
  end
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Access = protected )
    
    Radius (1, 3) double
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = Ellipsoid(major, minor1, minor2)
      %% ELLIPSOID
      
      
      
      obj@geometry.Geometry();
      obj@geometry.SpatialGeometry();
      
      set( ...
          obj ...
        , 'Radius', [ major , minor1 , minor2 ] ...
      );
      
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
  
  
  
  %% GETTERS
  methods
    
    function v = get.MajorRadius(obj)
      %% GET.MAJORRADIUS
      
      
      
      v = obj.Radius(1);
      
    end
    
    
    function v = get.MinorRadius(obj)
      %% MINORRADIUS
      
      
      
      v = obj.Radius([2,3]);
      
    end
    
  end
  
  
  
  %% PROTECTED GEOMETRY METHODS
  methods ( Access = protected )
    
    function it = inertiatensorImpl(obj)
      %% INERTIATENSORIMPL
      
      
      
      a = obj.Radius(1);
      b = obj.Radius(2);
      c = obj.Radius(3);
      
      a2 = a * a;
      b2 = b * b;
      c2 = c * c;

      it = 1 / 5 * m * diag([ b2 + c2 , a2 + c2 , a2 + b2 ]);
      
    end
    
  end
  
end
