classdef TimeseriesChartContainer < smms.graphics.ChartContainer
  %% TIMESERIESCHARTCONTAINER
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    Time (:,1) double
    
  end
  
  
  
  %% CONCRETE GRAPHICS METHODS
  methods ( Access = protected )
    
    function decorateImpl(obj)
      %% DECORATEIMPL
      
      
      
      viz.style.timeseries(getAxes(obj));
      
    end
    
  end
  
end
