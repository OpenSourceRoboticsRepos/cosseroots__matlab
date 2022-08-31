classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) PointMass < visualization.shape.SpatialShape
  %% POINTMASS
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = PointMass()
      %% POINTMASS
      
      
      
      obj@visualization.shape.SpatialShape();
      
    end
    
  end
  
  
  
  %% MIXIN METHODS
  methods ( Access = protected )
    
    function f = facesImpl(obj)
      %% FACESIMPL
      
      
      
      f = 1;
      
    end
    
    
    function v = verticesImpl(obj)
      %% VERTICESIMPL
      
      
      
      v = zeros(1, 3);
      
    end
    
  end
  
end
