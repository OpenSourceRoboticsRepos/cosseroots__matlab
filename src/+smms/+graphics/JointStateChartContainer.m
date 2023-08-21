classdef JointStateChartContainer < smms.graphics.mixin.ChartContainer ...
    & smms.graphics.mixin.TimeseriesChart
  %% JOINTSTATECHARTCONTAINER
  %
  % JOINTACTUATIONCHARTCONTAINER(T, Q, QDOT)
  %
  % Inputs:
  %
  %   T                       Nx1 array of time values.
  %
  %   Q                       NxV array of joint position values over time.
  %
  %   QDOT                    NxV array of joint velocity values over time.
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    Q (:, :) double
    
    Qdot (:, :) double
    
  end
  
  
  
  %% DEPENDENT READ-ONLY PROPERTIES
  properties ( Dependent , SetAccess = protected )
    
    % Number of generalized coordinates
    NumQ (1, 1) double
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.NumQ(obj)
      %% GET.NUMQ
      
      
      
      v = min(size(obj.Q, 2), size(obj.Qdot, 2));
      
    end
    
  end
  
  
  
  %% CONCRETE GRAPHICS METHODS
  methods ( Access = protected )
    
    function setupImpl(obj)
      %% SETUPIMPL
      
      
      
      hl = getLayout(obj);
      
      obj.Children = [ ...
          smms.graphics.JointPositionChart(nexttile(hl), 'Time', obj.Time, 'Q', obj.Q) ...
        , smms.graphics.JointVelocityChart(nexttile(hl), 'Time', obj.Time, 'Qdot', obj.Qdot) ...
      ];
      
      hl.Tag = 'JointStateChartContainer';
      
    end
    
    
    function updateImpl(obj)
      %% UPDATEIMPL
      
      
      
      obj.Children(1).Time = obj.Time;
      obj.Children(1).Q = obj.Q;
      update(obj.Children(1));
      
      obj.Children(2).Time = obj.Time;
      obj.Children(2).Qdot = obj.Qdot;
      update(obj.Children(2));
      
    end
    
    
    function decorateImpl(obj)
      %% DECORATEIMPL
      
      
      
      % Decorate children
      decorate(obj.Children(1));
      decorate(obj.Children(2));
      
      % Decorate layout
      hl = getLayout(obj);
      
      % Title
      hl.Title.Interpreter = 'latex';
      hl.Title.String      = 'Joint state';
      hl.Title.FontSize    = 14;
      
      % Copy XLabel from one of the axes to the layout
      hl.XLabel.Interpreter = obj.Children(2).Axes.XAxis.Label.Interpreter;
      hl.XLabel.String = obj.Children(2).Axes.XAxis.Label.String;
      
      % Remove all labels in the children
      obj.Children(1).Axes.XLabel.String = [];
      obj.Children(2).Axes.XLabel.String = [];
      
      obj.Children(1).Axes.Title.FontSize = 0.80 * obj.Children(1).Axes.Title.FontSize;
      obj.Children(2).Axes.Title.FontSize = 0.80 * obj.Children(2).Axes.Title.FontSize;
      
      % Link range of X-axes in all plots
      linkaxes([ obj.Children.Axes ], 'x');
      
    end
    
  end
  
end
