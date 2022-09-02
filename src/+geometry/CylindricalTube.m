classdef CylindricalTube < geometry.Geometry ...
    & geometry.SpatialGeometry
  %% CYLYNDRICALTUBE
  %
  % CYLYNDRICALTUBE(RINNER, ROUTER, HEIGHT)
  
  
  
  %% DEPENDENT READ-ONLY PROPERTIES
  properties ( Dependent , SetAccess = protected )
    
    InnerRadius (1, 1) double
    
    OuterRadius (1, 1) double
    
    Height (1, 1) double
    
  end
  
  
  
  %% INTERNAL PROPERTIES
  properties ( SetAccess = protected )
    
    Dimensions (1, 3) double
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = CylindricalTube(ri, ro, h)
      %% CYLINDRICALTUBE
      
      
      
      % CYLINDRICALTUBE(RINNER, ROUTER, HEIGHT)
      narginchk(3, 3);
      
      % CYLINDRICALTUBE(___)
      % OBJ = CYLINDRICALTUBE(___)
      nargoutchk(0, 1);
      
      obj@geometry.Geometry();
      obj@geometry.SpatialGeometry();
      
      set( ...
          obj ...
        , 'Dimensions', [ sort([ri, ro]) , h ] ...
      );
      
    end
    
  end
  
  
  
  %% STATIC CONSTRUCTORS
  methods ( Static )
    
    function obj = unit()
      %% UNIT
      
      
      
      obj = geometry.CylindricalTube(0.0 , 1.0, 1.0);
      
    end
    
    
    function obj = cylinder(radius, height)
      %% CYLINDER
      
      
      
      % CYLINDER(RADIUS, HEIGHT)
      narginchk(2, 2);
      
      % CYLINDER(___)
      % OBJ = CYLINDER(___)
      nargoutchk(0, 1);
      
      obj = geometry.CylindricalTube(0.0 , radius, height);
      
    end
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.InnerRadius(obj)
      %% GET.INNERRADIUS
      
      
      
      v = obj.Dimensions(1);
      
    end
    
    
    function v = get.OuterRadius(obj)
      %% GET.OUTERRADIUS
      
      
      
      v = obj.Dimensions(2);
      
    end
    
    
    function v = get.Height(obj)
      %% GET.HEIGHT
      
      
      
      v = obj.Dimensions(3);
      
    end
    
  end
  
  
  
  %% PROTECTED GEOMETRY METHODS
  methods ( Access = protected )
    
    function it = inertiatensorImpl(obj)
      %% INERTIATENSORIMPL
      
      
      
      ri = obj.Radius(1);
      ro = obj.Radius(2);
      
      ri2 = ri * ri;
      ro2 = ro * ro;
      h2   = h * h;

      it = 1 / 12 * m * diag([ 3 * ( ri2 + ro2) + h2 , 3 * ( ri2 + ro2 ) + h2 , 6 * ( ri2 + rr2r2 ) ]);
      
    end
    
  end
  
end
