classdef Cuboid < geometry.Geometry ...
    & geometry.SpatialGeometry
  %% CUBOID
  %
  % CUBOID(WIDTH, DEPTH, HEIGHT)
  
  
  
  %% READ-ONLY DEPENDENT PROPERTIES
  properties ( Dependent , SetAccess = protected )
    
    Width (1, 1) double
    
    Depth (1, 1) double
    
    Height (1, 1) double
    
  end
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Access = protected )
    
    Dimensions (1, 3) double
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = Cuboid(w, d, h)
      %% CUBOID
      
      
      
      obj@geometry.Geometry();
      obj@geometry.SpatialGeometry();
      
      set( ...
          obj ...
        , 'Dimensions', [ w , d , h ] ...
      );
      
    end
    
  end
  
  
  
  %% STATIC CONSTRUCTORS
  methods ( Static )
    
    function obj = unit()
      %% UNIT
      
      
      
      obj = geometry.Cuboid(1, 1, 1);
      
    end
    
    
    function obj = cube(s)
      %% CUBE
      
      
      
      % CUBE(S)
      narginchk(1, 1);
      
      % CUBE(___)
      % OBJ = CUBE(___)
      nargoutchk(0, 1);
      
      obj = geometry.Cuboid(s, s, s);
      
    end
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.Depth(obj)
      %% GET.DEPTH
      
      
      
      v = obj.Dimensions(2);
      
    end
    
    
    function v = get.Height(obj)
      %% GET.HEIGHT
      
      
      
      v = obj.Dimensions(3);
      
    end
    
    
    function v = get.Width(obj)
      %% GET.WIDTH
      
      
      
      v = obj.Dimensions(1);
      
    end
    
  end
  
  
  
  %% PROTECTED GEOMETRY METHODS
  methods ( Access = protected )
    
    function it = inertiatensorImpl(obj)
      %% INERTIATENSORIMPL
      
      
      
      % Get all dimensions
      dim = obj.Dimensions;
      
      % Get width, depth, height
      w = dim(1);
      d = dim(2);
      h = dim(3);
      
      % Calculate their squares
      w2 = w * w;
      d2 = d * d;
      h2 = h * h;
      
      % And calculate the inertia tensor
      it = 1 / 12 * diag([ h2 + d2 , w2 + h2 , w2 + d2 ]);
      
    end
    
  end
  
end
