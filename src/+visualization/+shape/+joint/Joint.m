classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) Joint < visualization.shape.Shape
  %% JOINT
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Joint()
      %% JOINT
      
      
      
      obj@visualization.shape.Shape();
      
    end
    
  end
  
  
  
  %% MIXIN METHODS
  methods ( Access = protected )
    
    function n = narginImpl(obj)
      %% NARGINIMPL
      
      
      n = 1;
      
    end
    
  end
  
end
