classdef Plate < geometry.Geometry ...
    & geometry.Planar
  %% PLATE
  %
  % PLATE(WIDTH, HEIGHT)
  
  
  
  %% READ-ONLY DEPENDENT PROPERTIES
  properties ( Dependent , SetAccess = protected )
    
    Width (1,1) double
    
    Height (1,1) double
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = Plate(varargin)
      %% PLATE
      
      
      
      % Construct object
      obj@geometry.Geometry();
      obj@geometry.Planar();
      
      % Set defaults
      set( ...
          obj ...
        , 'Dimensions', ones(1, 2) ...
      );
      
      % Set user-defined properties
      if nargin > 0
        set( ...
            obj ...
          , varargin{:} ...
        );
        
      end
      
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
  
  
  
  %% SETTERS
  methods
    
    function set.Height(obj, v)
      %% SET.HEIGHT
      
      
      
      obj.Dimensions(2) = v;
      
    end
    
    
    function set.Width(obj, v)
      %% SET.WIDTH
      
      
      
      obj.Dimensions(1) = v;
      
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
      
      
      
      % Get all dimensions
      dim = obj.Dimensions;
      
      % And split
      w = dim(1);
      h = dim(2);
      
      % Pre-calculate various products
      wh = w * h;
      hh = h * h;
      ww = w * w;
      
      % Calculate polar moment of inertia
      p = 1 / 6 * wh * ( ww + hh );
      
    end
    
  end
  
end
