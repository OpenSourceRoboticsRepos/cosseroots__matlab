classdef ( Abstract ) TimeseriesChart < smms.graphics.mixin.Chart
  %% TIMESERIESCHART
  %
  % TIMESERIESCHART('Time', T)
  %
  % Inputs:
  % 
  %   T                       Nx1 array of time coordinates.
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    Time (:, 1) double
    
  end
  
  
  
  %% CONCRETE GRAPHICS METHODS
  methods ( Access = protected )
    
    function decorateImpl(obj)
      %% DECORATEIMPL
      
      
      
      ax = getAxes(obj);
      
      viz.style.timeseries(ax);
      
      if numel(obj.Time) > 1
        ax.XAxis.Limits = sort(obj.Time([ 1 , end ]));
      end
      
    end
    
  end
  
end
