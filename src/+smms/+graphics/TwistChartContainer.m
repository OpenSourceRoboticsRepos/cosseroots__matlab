classdef TwistChartContainer < smms.graphics.mixin.ChartContainer ...
    & smms.graphics.mixin.TimeseriesChart
  %% TWISTCHARTCONTAINER
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Spatial twists of bodies
    V (:, 6, :) double
    
  end
  
  
  
  %% READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    Objects
    
  end
  
  
  
  
  %% CONCRETE GRAPHICS METHODS
  methods ( Access = protected )
    
    function setupImpl(obj)
      %% SETUPIMPL
      
      
      
      hl = tiledlayout(obj.Parent, 'flow');
      
      obj.Objects = [ ...
          smms.graphics.AngularTwistChartContainer(nexttile(hl), 'Time', obj.Time, 'V', obj.V) ...
        , smms.graphics.LinearTwistChartContainer(nexttile(hl), 'Time', obj.Time, 'V', obj.V) ...
      ];
      
      hl.Tag = 'TwistStateChartContainer';
      
      obj.Children = hl;
      
    end
    
    
    function updateImpl(obj)
      %% UPDATEIMPL
      
      
      
      obj.Objects(1).Time = obj.Time;
      obj.Objects(1).V    = obj.V;
      update(obj.Objects(1));
      
      obj.Objects(2).Time = obj.Time;
      obj.Objects(2).V    = obj.V;
      update(obj.Objects(2));
      
    end
    
    
    function decorateImpl(obj)
      %% DECORATEIMPL
      
      
      
      % Decorate children
      decorate(obj.Objects(1));
      decorate(obj.Objects(2));
      
      % Decorate layout
      hl = obj.Children;
      
      % Title
      hl.Title.Interpreter = 'latex';
      hl.Title.String      = 'Angular and Linear Twists';
      hl.Title.FontSize    = 14;
      
      % Copy XLabel from one of the axes to the layout
      hl.XLabel.Interpreter = obj.Objects(2).Axes.XAxis.Label.Interpreter;
      hl.XLabel.String      = obj.Objects(2).Axes.XAxis.Label.String;
      
      % Remove all labels in the children
      obj.Objects(1).Axes.XLabel.String = [];
      obj.Objects(2).Axes.XLabel.String = [];
      
      % Reduce font size of titles in nested axes
      obj.Objects(1).Axes.Title.FontSize = 0.80 * obj.Objects(1).Axes.Title.FontSize;
      obj.Objects(2).Axes.Title.FontSize = 0.80 * obj.Objects(2).Axes.Title.FontSize;
      
      % Link range of X-axes in all plots
      linkaxes([ obj.Objects.Axes ], 'x');
      
    end
    
  end
  
end
