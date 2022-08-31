classdef CylindricalTube < geometry.SpatialGeometry
  %% CYLYNDRICALTUBE
  %
  % CYLYNDRICALTUBE(RINNER, ROUTERs, HEIGHT)
  
  
  
  %% READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    Radius (1, 2) double
    
    Height (1, 1) double
    
  end
  
  
  
  %% DEPENDENT READ-ONLY PROPERTIES
  properties ( Dependent , SetAccess = protected )
    
    InnerRadius (1, 1) double
    
    OuterRadius (1, 1) double
    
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
      
      obj@geometry.SpatialGeometry();
      
      set( ...
          obj ...
        , 'Radius', [ri, ro] ...
        , 'Height', h ...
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
      
      
      
      v = obj.Radius(1);
      
    end
    
    
    function v = get.OuterRadius(obj)
      %% GET.OUTERRADIUS
      
      
      
      v = obj.Radius(2);
      
    end
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.Radius(obj, r)
      %% SET.RADIUS
      
      
      
      obj.Radius = sort(r);
      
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
