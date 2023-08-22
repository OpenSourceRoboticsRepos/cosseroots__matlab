classdef SMMSTreeChart < smms.graphics.mixin.SMMSTreeChart
  %% SMMSTREECHART
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    Q (:, 1) double
    
  end
  
  
  
  %% CONCRETE GRAPHICS METHODS
  methods ( Access = protected )
    
    function setupImpl(obj)
      %% SETUPIMPL
      
      
      
      obj.Children = draw(obj.SMMSTree, obj.Q);
      
    end
    
    
    function updateImpl(obj)
      %% UPDATEIMPL
      
      
      
      redraw(obj.SMMSTree, obj.Children, obj.Q);
      
    end
    
  end
  
end
