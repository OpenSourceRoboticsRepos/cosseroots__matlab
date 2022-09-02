classdef Plate < geometry.Geometry ...
    & geometry.PlanarGeometry
  %% PLATE
  %
  % PLATE(WIDTH, HEIGHT)
  
  
  
  %% READ-ONLY DEPENDENT PROPERTIES
  properties ( Dependent , SetAccess = protected )
    
    Width (1,1) double
    
    Height (1,1) double
    
  end
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Access = protected )
    
    Dimensions (1, 2) double
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = Plate(w, h)
      %% PLATE
      
      
      
      obj@geometry.Geometry();
      obj@geometry.PlanarGeometry();
      
      set( ...
          obj ...
        , 'Dimensions', [ w , h ] ...
      );
      
    end
    
  end
  
  
  
  %% STATIC CONSTRUCTORS
  methods ( Static )
    
    function obj = unit()
      %% UNIT
      
      
      
      obj = geometry.Plate(1.0, 1.0);
      
    end
    
    
    function obj = square(w)
      %% SQUARE
      
      
      
      % SQUARE(W)
      narginchk(1, 1);
      
      % SQUARE(___)
      % OBJ = SQUARE(___)
      nargoutchk(0, 1);
      
      obj = geometry.Plate(w, w);
      
    end
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.Height(obj)
      %% GET.HEIGHT
      
      
      
      v = obj.Dimensions(2);
      
    end
    
    
    function v = get.Width(obj)
      %% GET.WIDTH
      
      
      
      v = obj.Dimensions(1);
      
    end
    
  end
  
  
  
  %% PROTECTED GEOMETRY METHODS
  methods ( Access = protected )
    
    function a = areaImpl(obj)
      %% AREA
      
      
      
      % Calculate area
      a = prod(obj.Dimensions);
      
    end
    
    
    function p = planarmomentofareaImpl(obj)
      %% PLANARMOMENTOFAREAIMPL
      
      
      
      % Get dimensions
      dim = obj.Dimensions;
      % And width and height
      w = dim(1);
      h = dim(2);
      
      % Calculate some intermediate values
      wh = w * h;
      hh = h * h;
      ww = w * w;
      
      % Calculate planar moment of inertia
      p = 1 / 12 * wh .* diag([ hh , ww ]);
      
      
    end
    
    
    function p = polarmomentofareaImpl(obj)
      %% POLARMOMENTOFAREAIMPL
      
      
      
      % Get dimensions
      dim = obj.Dimensions;
      % And width and height
      w = dim(1);
      h = dim(2);
      
      % Calculate some intermediate values
      wh = w * h;
      hh = h * h;
      ww = w * w;
      
      % Calculate polar moment of inertia
      p = 1 / 6 * wh * ( ww + hh );
      
    end
    
  end
  
end
