classdef ( InferiorClasses = {?matlab.graphics.axis.Axes} ) Free < visualization.shape.joint.Joint
  %% PRISMATIC
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Free()
      %% PRISMATIC
      
      
      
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
