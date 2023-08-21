classdef PathseriesChartContainer < smms.graphics.ChartContainer
  %% PATHSERIESCHARTCONTAINER
  %
  % PATHSERIESCHARTCONTAINER(X)
  %
  % Inputs:
  % 
  %   X                       Nx1 array of path coordinates.
  
  
  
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
