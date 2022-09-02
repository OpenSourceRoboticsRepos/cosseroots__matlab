classdef PointMass < geometry.Geometry ...
    & geometry.SpatialGeometry
  %% POINTMASS
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = PointMass()
      %% POINTMASS
      
      
      
      obj@geometry.Geometry();
      obj@geometry.SpatialGeometry();
      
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
