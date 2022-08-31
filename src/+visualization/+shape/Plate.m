classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) Plate < visualization.shape.PlanarShape
  %% PLATE
  %
  % PLATE(WIDTH, HEIGHT)
  
  
  
  %% READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    Width (1,1) double
    
    Height (1,1) double
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = Plate(w, h)
      %% PLATE
      
      
      
      obj@visualization.shape.PlanarShape();
      
      set( ...
          obj ...
        , 'Width', w ...
        , 'Height', h ...
      );
      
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
    
    function v = verticesImpl(obj)
      %% VERTICESIMPL
      
      
      
      % Build coordinates
      v = 1 / 2 .* cat( ...
              2 ...
            , obj.Width  .* [ +1 ; -1 ; -1 ; +1 ; +1 ] ...
            , obj.Height .* [ +1 ; +1 ; -1 ; -1 ; +1 ] ...
          );
      
    end
    
    
    function f = facesImpl(obj)
      %% FACESIMPL
      
      
      
      f = [ 1 , 2 , 3 , 4 ];
      
    end
    
  end
  
end
