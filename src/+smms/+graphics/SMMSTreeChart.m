classdef SMMSTreeChart < smms.graphics.mixin.SMMSTreeChart
  %% SMMSTREECHART
  %
  % SMMSTREECHART('SMMSTree', SMMSTree, 'Q', Q)
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    Q (:, 1) double
    
  end
  
  
  
  %% CONCRETE GRAPHICS METHODS
  methods ( Access = protected )
    
    function setupImpl(obj)
      %% SETUPIMPL
      
      
      
      % If no state has been defined, we will set a default one
      if isempty(obj.Q)
        obj.Q = configurationHome(obj.SMMSTree);
        
      end
      
      obj.Children = draw(obj.SMMSTree, obj.Q);
      
    end
    
    
    function updateImpl(obj)
      %% DRAWIMPL
      
      
      
      redraw(obj.SMMSTree, obj.Children, obj.Q);
      
    end
    
  end
  
end
