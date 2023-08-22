classdef ( Abstract ) TimeseriesChartContainer < smms.graphics.mixin.ChartContainer
  %% TIMESERIESCHARTCONTAINER
  %
  % TIMESERIESCHARTCONTAINER('Time', T)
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
      
      
      
      hl = getLayout(obj);
      
      % Title configuration
      hl.Title.Interpreter = 'latex';
      hl.Title.FontSize    = 14;
      
      % Loop through all children to remove their X-Axes and put the on the
      % layout
      hl.XLabel.Interpreter = 'latex';
      hl.XLabel.String      = hl.Children(1).XAxis.Label.String;
      for ic = 1:numel(obj.Children)
        obj.Children(ic).Axes.XAxis.Label.String = '';
        obj.Children(ic).Axes.Title.FontSize = 0.80 * hl.Title.FontSize;
      end
      
      % Link all axes' x-axis
      linkaxes([ obj.Children.Axes ], 'x');
      
    end
    
  end
  
end
