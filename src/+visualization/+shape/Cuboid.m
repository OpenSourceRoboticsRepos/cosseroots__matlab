classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) Cuboid < visualization.shape.SpatialShape
  %% CUBOID
  %
  % CUBOID(WIDTH, DEPTH, HEIGHT)
  
  
  
  %% PUBLIC PROPERTIES
  properties ( SetAccess = protected )
    
    Width (1,1) double
    
    Depth (1,1) double
    
    Height (1,1) double
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = Cuboid(w, d, h)
      %% CUBOID
      
      
      
      obj@visualization.shape.SpatialShape();
      
      obj.Width  = w;
      obj.Depth  = d;
      obj.Height = h;
      
      obj.InertiaTensor = inertia_tensor(obj);
      
    end
    
  end
  
  
  
  %% STATIC CONSTRUCTORS
  methods ( Static )
    
    function obj = unit()
      %% UNIT
      
      
      
      obj = visualization.shape.Cuboid(1, 1, 1);
      
    end
    
    
    function obj = cube(s)
      %% CUBE
      
      
      
      % CUBE(S)
      narginchk(1, 1);
      
      % CUBE(___)
      % OBJ = CUBE(___)
      nargoutchk(0, 1);
      
      obj = visualization.shape.Cuboid(s, s, s);
      
    end
    
  end
  
  
  
  %% GEOMETRY PROPERTIES
  methods ( Access = protected )
  
    function it = make_inertia_tensor(obj)
      %% MAKE_INERTIA_TENSOR
      
      
      
      w = obj.Width;
      d = obj.Depth;
      h = obj.Height;
      
      ww = w * w;
      dd = d * d;
      hh = h * h;
      
      it = 1 / 12 * diag([ ww + dd , dd + hh , ww + hh ]);
      
    end
    
  end
  
  
  
  %% MIXIN METHODS
  methods ( Access = protected )
    
    function canvasImpl(obj, ax, varargin)
      %% CANVASIMPL
      
      
      
      % Faces of patch
      f = [ ...
        [1, 2, 3, 4] ; ...
        [1, 2, 6, 5] ; ...
        [2, 3, 7, 6] ; ...
        [3, 4, 8, 7] ; ...
        [4, 1, 5, 8] ; ...
        [5, 6, 7, 8] ; ...
      ];
      
      % Create canvas
      obj.Canvas = patch( ...
          ax ...
        , 'Faces', f ...
        , 'Vertices', NaN(8, 3) ...
        , 'FaceColor', [ 0.666 , 0.666 , 0.666 ] ...
        , 'EdgeColor', [ 0.333 , 0.333 , 0.333 ] ...
        , 'LineWidth', 1.5 ...
      );
      
    end
    
    
    function drawImpl(obj, p, R, varargin)
      %% DRAWIMPL
      
      
      
      % Adjust coordinates: scale, rotate, shift
      XYZ = p + ...
        + R * ( obj.Scale .* cat( ...
            1 ...
          , obj.Width  * [ -1 , +1 , +1 , -1 , -1 , +1 , +1 , -1 ] ...
          , obj.Depth  * [ +1 , +1 , -1 , -1 , +1 , +1 , -1 , -1 ] ...
          , obj.Height * [ +1 , +1 , +1 , +1 , -1 , -1 , -1 , -1 ] ...
        ) ./ 2 ...
      );
      
      % Update canvas
      set( ...
          obj.Canvas ...
        , 'Vertices', transpose(XYZ) ...
      );
      
    end
    
  end
  
end
