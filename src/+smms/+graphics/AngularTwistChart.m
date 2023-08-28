classdef AngularTwistChart < smms.graphics.mixin.TimeseriesChart ....
    & smms.graphics.mixin.TwistChart
  %% ANGULARTWISTCHART
  
  
  
  %% PUBLIC DEPENDENT PROPERTIES
  properties ( Dependent )
    
    % Angular twists [ T , W , B ]
    W (:, 3, :)
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.W(obj)
      %% GET.W
      
      
      
      v = obj.Twist;
      
    end
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.W(obj, v)
      %% SET.W
      
      
      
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
      hold(ax, 'on');
      
      % Loop over each body
      for ib = 1:nb
        % Create a group to hold the angular and linear groups
        obj.Children(ib) = hggroup( ...
            ax ...
          , 'Tag', sprintf('B%.0f', ib) ...
        );
        
        % Plot components
        for ic = 1:obj.NumTwist
          plot( ...
              ax ...
            , NaN, NaN ...
            , 'LineStyle'   , '-' ...
            , 'Parent'      , obj.Children(ib) ...
            , 'DisplayName' , sprintf('$ %s_{ %.0f } $', obj.AngularName, ic) ...
            , 'Tag'         , sprintf('W%.0f', ic) ...
          );
          
        end
        
      end
      
    end
    
    
    function updateImpl(obj)
      %% UPDATEIMPL
      
      
      
      % Call parent's update method
      updateImpl@smms.graphics.mixin.TimeseriesChart(obj);
      
      % Loop over each body
      nb = obj.NumBody;
      for ib = 1:nb
        % Get group for body
        hc = findobj(obj.Children, 'Tag', sprintf('B%.0f', ib));
        
        % Update components
        for ic = 1:obj.NumTwist
          set( ...
              findobj( ...
                  hc ...
                , 'Tag', sprintf('W%.0f', ic) ...
              ) ...
            , 'XData', obj.Time ...
            , 'YData', obj.W(:,ic,ib) ...
          );
          
        end
        
      end
      
    end
    
    
    function decorateImpl(obj)
      %% DECORATEIMPL
      
      
      
      % First, let parent decorate the basics
      decorateImpl@smms.graphics.mixin.TimeseriesChart(obj);
      
      % Get axes object
      ax = getAxes(obj);
      
      % Title
      ax.Title.String = 'Angular Twists';
      
      % X-Axis
      
      % Y-Axis
      ax.YLabel.String = sprintf('$ %s / \\mathrm{ rad } \\, \\mathrm{ s }^{ -1 } $', obj.AngularName);
      
      % Tagging
      ax.Tag = 'AngularTwistChart';
      
    end
    
  end
  
end
