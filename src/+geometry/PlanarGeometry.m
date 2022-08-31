classdef PlanarGeometry < geometry.Geometry
  %% PLANARGEOMETRY
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = PlanarGeometry()
      %% PLANARGEOMETRY
      
      
      
      obj@geometry.Geometry();
      
    end
    
  end
  
  
  
  %% GEOMETRY METHODS
  methods ( Sealed )
    
    function a = area(obj)
      %% AREA
      
      
      
      a = areaImpl(obj);
      
    end
    
    
    function p = planarmomentofarea(obj)
      %% PLANARMOMENTOFAREA
      
      
      
      p = planarmomentofareaImpl(obj);
      
    end
    
    
    function p = polarmomentofarea(obj)
      %% POLARMOMENTOFAREA
      
      
      
      p = polarmomentofareaImpl(obj);
      
    end
    
    
    function [c, p] = momentofarea(obj)
      %% MOMENTOFAREA
      
      
      
      c = planarmomentofarea(obj);
      p = polarmomentofarea(obj);
      
    end
    
  end
  
  
  
  %% PROTECTED GEOMETRY METHODS
  methods ( Access = protected )
    
    function a = areaImpl(obj)
      %% AREAIMPL
      
      
      
      a = [];
      
    end
    
    
    function p = planarmomentofareaImpl(obj)
      %% PLANARMOMENTOFAREAIMPL
      
      
      
      p = zeros(2, 2);
      
    end
    
    
    function p = polarmomentofareaImpl(obj)
      %% POLARMOMENTOFAREAIMPL
      
      
      
      p = 0.0;
      
    end
    
  end
  
end
