classdef CylindricalTube < geometry.SpatialGeometry
  %% CYLYNDRICALTUBE
  %
  % CYLYNDRICALTUBE(RADIUS, HEIGHT)
  
  
  
  %% READ-ONLY PROPERTIES
  properties ( SetAccess = immutable )
    
    Radius (1, 2) double = [ 0.0 , 1.0 ];
    
    Height (1, 1) double = 1;
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = CylindricalTube(r, h)
      %% CYLINDRICALTUBE
      
      
      
      % CYLINDRICALTUBE(RADIUS, HEIGHT)
      narginchk(2, 2);
      
      % CYLINDRICALTUBE(___)
      % OBJ = CYLINDRICALTUBE(___)
      nargoutchk(0, 1);
      
      obj@geometry.SpatialGeometry();
      
      obj.Radius = sort(r);
      obj.Height = h;
      
    end
    
  end
  
  
  
  %% STATIC CONSTRUCTORS
  methods ( Static )
    
    function obj = unit()
      %% UNIT
      
      
      
      obj = geometry.CylindricalTube([0.0 , 1.0], 1.0);
      
    end
    
    
    function obj = cylinder(radius, height)
      %% CYLINDER
      
      
      
      % CYLINDER()
      % CYLINDER(RADIUS)
      % CYLINDER(RADIUS, HEIGHT)
      narginchk(0, 2);
      
      % CYLINDER(___)
      % OBJ = CYLINDER(___)
      nargoutchk(0, 1);
      
      % CYLINDER()
      if nargin < 1 || isempty(radius)
        radius = 1.0;
      end
      
      % CYLINDER(RADIUS)
      if nargin < 2 || isempty(height)
        height = 1.0;
      end
      
      obj = geometry.CylindricalTube([ 0.0 , radius ], height);
      
    end
    
  end
  
  
  
  %% INTERNAL METHODS
  methods ( Access = protected )
    
    function it = make_inertia_tensor(obj)
      %% MAKE_INERTIA_TENSOR
      
      
      
      r = obj.Radius;
      h = obj.Height;
      
      r1 = r(1);
      r2 = r(2);
      
      r1r1 = r1 * r1;
      r2r2 = r2 * r2;
      hh   = h * h;
      
      r1r1_r2r2 = r1r1 + r2r2;
      
      it = 1 / 12 * diag([3 * r1r1_r2r2 + hh , 3 * r1r1_r2r2 + hh , 6 * 3 * r1r1_r2r2 ]);
      
    end
    
  end
  
end
