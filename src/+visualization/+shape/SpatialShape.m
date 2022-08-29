classdef SpatialShape < visualization.shape.Shape
  %% SPATIALSHAPE
  
  
  
  %% PUBLIC READ-ONLY PROPERTIES
  properties ( Dependent )
    
    InertiaTensor (3, 3) double
    
  end
  
  
  
  %% PROPERTY CACHE
  properties ( Access = protected )
    
    InertiaTensor_
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = SpatialShape()
      %% SPATIALSHAPE
      
      
      
      obj@visualization.shape.Shape();
      
    end
    
  end
  
  
  
  %% INTERNAL METHODS
  methods ( Access = protected )
    
    function it = make_inertia_tensor(obj)
      %% MAKE_INERTIA_TENSOR
      
      
      
      it = zeros(3, 3);
      
    end
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.InertiaTensor(obj)
      %% GET.INERTIATENSOR
      
      
      
      % If inertia tensor not yet cached, calculate it
      if isempty(obj.InertiaTensor_)
        obj.InertiaTensor_ = make_inertia_tensor(obj);
        
      end
      
      % Use cached result
      v = obj.InertiaTensor_;
      
    end
    
  end
  
  
  
  %% CONCRETE METHODS
  methods ( Access = protected )
    
    function hp = drawImpl(obj, ax, p, R, varargin)
      %% DRAWIMPL
      
      
      
      hp = gobjects(1, 0);
      
    end
    
    
    function redrawImpl(obj, hp, p, R, varargin)
      %% REDRAWIMPL
    end
    
  end
  
end
