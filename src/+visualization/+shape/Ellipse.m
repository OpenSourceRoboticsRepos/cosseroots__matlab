classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) Ellipse < geometry.Ellipse ...
    & visualization.shape.Shape ...
    & visualization.shape.PlanarShape
  %% ELLIPSE
  %
  % ELLIPSE(RADIUS)
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Access = protected )
    
    NFaces (1, 1) double
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = Ellipse(major, minor)
      %% ELLIPSE
      
      
      
      obj@geometry.Ellipse(major, minor);
      obj@visualization.shape.Shape();
      obj@visualization.shape.PlanarShape();
      
      set( ...
          obj ...
        , 'NFaces', 23 ...
      );
      
    end
    
  end
  
  
  
  %% STATIC CONSTRUCTORS
  methods ( Static )
    
    function obj = unit()
      %% UNIT
      
      
      
      obj = visualization.shape.Ellipse(0.5, 0.5);
      
    end
    
    
    function obj = circle(r)
      %% CIRCLE
      
      
      
      obj = visualization.shape.Ellipse(r, r);
      
    end
    
  end
  
  
  
  %% VISUALIZATION METHODS
  methods ( Access = protected )
    
    function v = verticesImpl(obj)
      %% VERTICESIMPL
      
      
      
      % Angle of rotation
      phi = reshape(linspace(0, 2 * pi, obj.NFaces + 1), [], 1);
      phi(end) = [];
      
      % Create unit sphere
      X = cos(phi);
      Y = sin(phi);
      
      % Build coordinates
      v = cat( ...
          2 ...
        , obj.Radius(1) * X ...
        , obj.Radius(2) * Y ...
      );
      
    end
    
    
    function f = facesImpl(obj)
      %% FACESIMPL
      
      
      
      f = 1:obj.NFaces;
      
    end
    
  end
  
end
