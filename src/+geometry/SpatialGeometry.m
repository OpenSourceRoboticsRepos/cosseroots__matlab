classdef SpatialGeometry < geometry.Geometry
  %% SPATIALGEOMETRY
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = SpatialGeometry()
      %% SPATIALGEOMETRY
      
      
      
      obj@geometry.Geometry();
      
    end
    
  end
  
  
  
  %% GEOMETRY METHODS
  methods ( Sealed )
    
    function it = inertiatensor(obj)
      %% INERTIATENSOR
      
      
      
      it = inertiatensorImpl(obj);
      
    end
    
  end
  
  
  
  
  %% PROTECTED GEOMETRY METHODS
  methods ( Access = protected )
    
    function it = inertiatensorImpl(obj)
      %% INERTIATENSORIMPL
      
      
      
      it = zeros(3, 3);
      
    end
    
  end
  
end
