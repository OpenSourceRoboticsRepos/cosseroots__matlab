classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) Cuboid < geometry.Cuboid ...
    & visualization.shape.Shape ...
    & visualization.shape.SpatialShape
  %% CUBOID
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Cuboid(w, d, h)
      %% CUBOID
      
      
      
      obj@geometry.Cuboid(w, d, h);
      obj@visualization.shape.Shape();
      obj@visualization.shape.SpatialShape();
      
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
      v = 1 / 2 .* [ ...
        -1 , +1 , -1 ; ...
        +1 , +1 , -1 ; ...
        +1 , -1 , -1 ; ...
        -1 , -1 , -1 ; ...
        -1 , +1 , +1 ; ...
        +1 , +1 , +1 ; ...
        +1 , -1 , +1 ; ...
        -1 , -1 , +1 ; ...
      ] .* repmat(obj.Dimensions, 8, 1);
      
    end
    
  end

end
