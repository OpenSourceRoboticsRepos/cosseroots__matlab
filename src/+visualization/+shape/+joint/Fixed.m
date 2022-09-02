classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) Fixed < visualization.shape.joint.Joint
  %% FIXED
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Fixed()
      %% FIXED
      
      
      
      obj@visualization.shape.joint.Joint();
      
    end
    
  end
  
  
  
  %% MIXIN METHODS
  methods ( Access = protected )
    
    function f = facesImpl(obj, q)
      %% FACESIMPL
      
      
      
      f = [];
      
    end
    
    
    function v = verticesImpl(obj, q)
      %% VERTICESIMPL
      
      
      
      v = [];
      
    end
    
  end
  
end
