classdef Cuboid < geometry.Geometry ...
    & geometry.Spatial
  %% CUBOID
  %
  % CUBOID(WIDTH, DEPTH, HEIGHT)
  
  
  
  %% READ-ONLY DEPENDENT PROPERTIES
  properties ( Dependent , SetAccess = protected )
    
    Width  (1, 1) double
    
    Depth  (1, 1) double
    
    Height (1, 1) double
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = Cuboid(varargin)
      %% CUBOID
      
      
      
      % Construct object
      obj@geometry.Geometry();
      obj@geometry.Spatial();
      
      % Set defaults
      set( ...
          obj ...
        , 'Dimensions', ones(1, 3) ...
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
  
  
  
  %% SETTERS
  methods
    
    function set.Depth(obj, v)
      %% SET.DEPTH
      
      
      
      obj.Dimensions(2) = v;
      
    end
    
    
    function set.Height(obj, v)
      %% SET.HEIGHT
      
      
      
      obj.Dimensions(3) = v;
      
    end
    
    
    function set.Width(obj, v)
      %% SET.WIDTH
      
      
      
      obj.Dimensions(1) = v;
      
    end
    
  end
  
  
  
  %% PROTECTED GEOMETRY METHODS
  methods ( Access = protected )
    
    function it = inertiatensorImpl(obj)
      %% INERTIATENSORIMPL
      
      
      
      % Get all dimensions
      dims = obj.Dimensions;
      
      % And split
      w = dims(1);
      d = dims(2);
      h = dims(3);
      
      % Pre-calculate various products
      w2 = w * w;
      d2 = d * d;
      h2 = h * h;
      
      % And calculate the inertia tensor
      it = 1 / 12 * diag([ h2 + d2 , w2 + h2 , w2 + d2 ]);
      
    end
    
  end
  
end
