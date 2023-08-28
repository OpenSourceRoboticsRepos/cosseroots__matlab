classdef LinearTwistNormChart < smms.graphics.mixin.TimeseriesChart ...
    & smms.graphics.mixin.TwistChart
  %% LINEARTWISTNORMCHART
  
  
  
  %% PUBLIC DEPENDENT PROPERTIES
  properties ( Dependent )
    
    % Linear twists [ T , U , B ]
    U (:, 3, :)
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.U(obj)
      %% GET.U
      
      
      
      v = obj.Twist;
      
    end
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.U(obj, v)
      %% SET.U
      
      
      
      obj.Twist = v;
      
    end
    
  end
  
  
  
  %% CONCRETE CHART METHODS
  methods ( Access = protected )
    
    function setupImpl(obj)
      %% SETUPIMPL
      
      
      
      % Call parent's setup method
      setupImpl@smms.graphics.mixin.TimeseriesChart(obj);
      
      % Prepare place holder for graphics objects
      nb = obj.NumBody;
      obj.Children = gobjects(nb, 1);
      
      % Prepare axes object
      ax = getAxes(obj);
      oldhold = ishold(ax);
      if ~oldhold
        hold(ax, 'on');
        coHold = onCleanup(@() hold(ax, 'off'));
      end
      
      % Loop over each body
      for ib = 1:nb
        % Simple plot
        obj.Children(ib) = plot( ...
            ax ...
          , NaN, NaN ...
          , 'LineStyle'   , '-' ...
          , 'DisplayName' , sprintf('Body $ %0.f $', ib) ...
          , 'Tag'         , sprintf('B%.0f', ib) ...
        );
        
      end
      
    end
    
    
    function updateImpl(obj)
      %% UPDATEIMPL
      
      
      
      % Call parent's update method
      updateImpl@smms.graphics.mixin.TimeseriesChart(obj);
      
      % Loop over each body
      nb = obj.NumBody;
      for ib = 1:nb
        set( ...
            findobj( ...
                obj.Children ...
              , 'Tag', sprintf('B%.0f', ib) ...
            ) ...
          , 'XData', obj.Time ...
          , 'YData', vecnorm(obj.U(:,:,ib), 2, 2) ...
        );
          
      end
      
    end
    
    
    function decorateImpl(obj)
      %% DECORATEIMPL
      
      
      
      % First, let parent decorate the basics
      decorateImpl@smms.graphics.mixin.TimeseriesChart(obj);
      
      % Get axes object
      ax = getAxes(obj);
      
      % Title
      ax.Title.Interpreter = 'latex';
      ax.Title.String      = 'Linear Twists Norm';
      
      % X-Axis
      
      % Y-Axis
      ax.YLabel.Interpreter = 'latex';
      ax.YLabel.String      = sprintf('$ \\Vert %s \\Vert / \\mathrm{ m } \\, \\mathrm{ s }^{ -1 } $', obj.LinearName);
      
      % Tagging
      ax.Tag = 'LinearTwistNormChart';
      
    end
    
  end
  
end
