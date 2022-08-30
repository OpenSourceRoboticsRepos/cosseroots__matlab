classdef SpatialShape < visualization.shape.Shape
  %% SPATIALSHAPE
  
  
  
  %% PUBLIC READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    InertiaTensor (3, 3) double
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = SpatialShape()
      %% SPATIALSHAPE
      
      
      
      obj@visualization.shape.Shape();
      
      obj.InertiaTensor = inertia_tensor(obj);
      
    end
    
  end
  
  
  
  %% INTERNAL METHODS
  methods
    
    function it = inertia_tensor(obj)
      %% INERTIA_TENSOR
      
      
      
      it = zeros(3, 3);
      
    end
    
  end
  
end
