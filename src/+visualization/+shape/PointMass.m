classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) PointMass < geometry.PointMass ...
    & visualization.shape.Shape ...
    & visualization.shape.SpatialShape
  %% POINTMASS
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = PointMass()
      %% POINTMASS
      
      
      
      obj@geometry.PointMass();
      obj@visualization.shape.Shape();
      obj@visualization.shape.SpatialShape();
      
    end
    
  end
  
  
  
  %% MIXIN METHODS
  methods ( Access = protected )
    
    function f = facesImpl(~)
      %% FACESIMPL
      
      
      
      f = 1;
      
    end
    
    
    function v = verticesImpl(~)
      %% VERTICESIMPL
      
      
      
      v = zeros(1, 3);
      
    end
    
    
    function s = defaultstyleImpl(~)
      %% DEFAULTSTYLEIMPL
      
      
      
      s = { ...
          'Marker'          , 'o' ...
        , 'MarkerSize'      , 12 ...
        , 'MarkerFaceColor' , [ 0.666 , 0.666 , 0.666 ] ...
        , 'MarkerEdgeColor' , [ 0.333 , 0.333 , 0.333 ] ...
      };
      
    end
    
  end
  
end
