classdef PointMass < geometry.Geometry ...
    & geometry.Spatial
  %% POINTMASS
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = PointMass()
      %% POINTMASS
      
      
      
      % Construct object
      obj@geometry.Geometry();
      obj@geometry.Spatial();
      
      % Set defaults
      set( ...
          obj ...
        , 'Dimensions', zeros(1, 0) ...
      );
      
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
