classdef PathseriesChartContainer < smms.graphics.ChartContainer
  %% PATHSERIESCHARTCONTAINER
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    Path (:, 1) double
    
  end
  
  
  
  %% CONCRETE GRAPHICS METHODS
  methods ( Access = protected )
    
    function decorateImpl(obj)
      %% DECORATEIMPL
      
      
      
      viz.style.pathseries(getAxes(obj));
      
    end
    
  end
  
end
