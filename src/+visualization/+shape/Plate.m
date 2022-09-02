classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) Plate < geometry.Plate ...
    & visualization.shape.Shape ...
    & visualization.shape.PlanarShape
  %% PLATE
  %
  % PLATE(WIDTH, HEIGHT)
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = Plate(w, h)
      %% PLATE
      
      
      
      obj@geometry.Plate(w, h);
      obj@visualization.shape.Shape();
      obj@visualization.shape.PlanarShape();
      
    end
    
  end
  
  
  
  %% STATIC CONSTRUCTORS
  methods ( Static )
    
    function obj = unit()
      %% UNIT
      
      
      
      obj = visualization.shape.Plate(1.0, 1.0);
      
    end
    
    
    function obj = square(w)
      %% SQUARE
      
      
      
      % SQUARE(W)
      narginchk(1, 1);
      
      % SQUARE(___)
      % OBJ = SQUARE(___)
      nargoutchk(0, 1);
      
      obj = visualization.shape.Plate(w, w);
      
    end
    
  end
  
  
  
  %% GEOMETRY METHODS
  methods ( Access = protected )
    
    function f = facesImpl(obj)
      %% FACESIMPL
      
      
      
      f = [ 1 , 2 , 3 , 4 ];
      
    end
    
    
    function v = verticesImpl(obj)
      %% VERTICESIMPL
      
      
      
      % Build coordinates
      v = 1 / 2 * [ ...
        -1 , +1 ; ...
        +1 , +1 ; ...
        +1 , -1 ; ...
        -1 , -1 ; ...
      ] .* repmat(obj.Dimensions, 4, 1);
      
    end
    
  end
  
end
