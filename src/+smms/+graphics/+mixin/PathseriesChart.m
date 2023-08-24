classdef ( Abstract ) PathseriesChart < smms.graphics.mixin.Chart
  %% PATHSERIESCHART
  %
  % PATHSERIESCHART('Path', X)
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
      
      
      
      ax = getAxes(obj);
      
      viz.style.pathseries(ax);
      
      if numel(obj.Path) > 1
        ax.XAxis.Limits = sort(obj.Path([ 1 , end ]));
      end
      
    end
    
  end
  
end
