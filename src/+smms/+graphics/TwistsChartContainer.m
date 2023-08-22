classdef TwistsChartContainer < smms.graphics.mixin.TimeseriesChartContainer
  %% TWISTSCHARTCONTAINER
  
  
  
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
      
      
      
      % First, call parent's setup method
      setupImpl@smms.graphics.mixin.TimeseriesChartContainer(obj);
      
      % Get layout
      hl = getLayout(obj);
      
      % Create children inside the given layout
      obj.Children = [ ...
          smms.graphics.AngularTwistsChart(hl, 'Time', obj.Time, 'V', obj.V) ...
        , smms.graphics.LinearTwistsChart(hl, 'Time', obj.Time, 'V', obj.V) ...
      ];
      
    end
    
    
    function updateImpl(obj)
      %% UPDATEIMPL
      
      
      
      % Update children
      obj.Children(1).Time = obj.Time;
      obj.Children(1).V    = obj.V;
      update(obj.Children(1));
      
      obj.Children(2).Time = obj.Time;
      obj.Children(2).V    = obj.V;
      update(obj.Children(2));
      
      % In the end, call parent's update method
      updateImpl@smms.graphics.mixin.TimeseriesChartContainer(obj);
      
    end
    
    
    function decorateImpl(obj)
      %% DECORATEIMPL
      
      
      
      % Decorate children
      decorate(obj.Children(1));
      decorate(obj.Children(2));
      
      % Call parent's decorator
      decorateImpl@smms.graphics.mixin.TimeseriesChartContainer(obj);
      
      % Decorate layout
      hl = getLayout(obj);
      
      % Title
      hl.Title.String = 'Angular and Linear Twists';
      
      % Tagging
      hl.Tag = 'TwistsStateChartContainer';
      
    end
    
  end
  
end
