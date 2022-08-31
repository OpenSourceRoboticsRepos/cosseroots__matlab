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
      
      set( ...
          obj ...
        , 'Width', w ...
        , 'Depth', d ...
        , 'Height', h ...
      );
      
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
  
  
  
  %% MIXIN METHODS
  methods ( Access = protected )
    
    function f = facesImpl(obj)
      %% FACESIMPL
      
      
      
      f = [ ...
        1 , 2 , 3 , 4 ; ...
        1 , 2 , 6 , 5 ; ...
        2 , 3 , 7 , 6 ; ...
        3 , 4 , 8 , 7 ; ...
        4 , 1 , 5 , 8 ; ...
        5 , 6 , 7 , 8 ; ...
      ];
      
    end
    
    
    function v = verticesImpl(obj)
      %% VERTICESIMPL
      
      
      
      % Build coordinates
      v = 1 / 2 .* cat( ...
          2 ...
        , obj.Width  * [ -1 ; +1 ; +1 ; -1 ; -1 ; +1 ; +1 ; -1 ] ...
        , obj.Depth  * [ +1 ; +1 ; -1 ; -1 ; +1 ; +1 ; -1 ; -1 ] ...
        , obj.Height * [ +1 ; +1 ; +1 ; +1 ; -1 ; -1 ; -1 ; -1 ] ...
      );
      
    end
    
  end
  
end
