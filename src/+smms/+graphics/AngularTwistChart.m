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
      
      % Create enough line styles for all bodies
      ls = ax.LineStyleOrder;
      nls = numel(ls);
      if nb > nls
        ls = padarray(ls, nb - nls, 'circular', 'post');
      end
      
      % Loop over each body
      for ib = 1:nb
        % Create a group to hold the angular and linear groups
        hg = hggroup( ...
            ax ...
          , 'Tag'         , sprintf('B%.0f', ib) ...
          , 'DisplayName' , sprintf('$ \\mathcal{ B }_{ %.0f } $', ib) ...
        );
        
        % Plot components
        for ic = 1:obj.NumTwist
          plot( ...
              ax ...
            , NaN, NaN ...
            , 'LineStyle'   , ls{ib} ...
            , 'Color'       , delta(ic, 3) ...
            , 'Parent'      , hg ...
            , 'DisplayName' , sprintf('$ %s_{ %0.f, %.0f } $', obj.AngularName, ib, ic) ...
            , 'Tag'         , sprintf('W%.0f', ic) ...
          );
          
        end
        
        if ~isempty(hg.Children)
          obj.Children(ib) = hg;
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
