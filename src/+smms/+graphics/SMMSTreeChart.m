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
      
      
      
      if isempty(obj.Q)
        obj.Q = configurationHome(obj.SMMSTree);
      end
      
      obj.Children = draw(obj.SMMSTree, obj.Q);
      
    end
    
    
    function drawImpl(obj)
      %% DRAWIMPL
      
      
      
      redraw(obj.SMMSTree, obj.Children, obj.Q);
      
    end
    
  end
  
end
