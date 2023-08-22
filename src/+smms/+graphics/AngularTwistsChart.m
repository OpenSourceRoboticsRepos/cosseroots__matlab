classdef AngularTwistsChart < smms.graphics.mixin.TwistsChart
  %% ANGULARTWISTSCHART
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Display variable for legend
    DisplayVariable (1, :) char = '\Omega'
    
  end
  
  
  
  %% CONCRETE CHART METHODS
  methods ( Access = protected )
    
    function setupImpl(obj)
      %% SETUPIMPL
      
      
      
      % Call parent's setup method
      setupImpl@smms.graphics.mixin.TwistsChart(obj);
      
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
        % Create a group to hold the angular and linear groups
        obj.Children(ib) = hggroup( ...
            ax ...
          , 'Tag', sprintf('Body %.0f', ib) ...
        );
        
        % Plot components
        for ic = 1:3
          % Angular
          plot( ...
              ax ...
            , obj.Time, obj.VAngular(:,ic,ib) ...
            , 'LineStyle'   , '-' ...
            , 'Parent'      , obj.Children(ib) ...
            , 'DisplayName' , sprintf('$ %s_{ %.0f } $', obj.DisplayVariable, ic) ...
            , 'Tag'         , sprintf('VAngular %.0f', ic) ...
          );
          
        end
        
      end
      
    end
    
    
    function updateImpl(obj)
      %% UPDATEIMPL
      
      
      
      % Call parent's update method
      updateImpl@smms.graphics.mixin.TwistsChart(obj);
      
      % Loop over each body
      nb = obj.NumBody;
      for ib = 1:nb
        % Get group for body
        hc = findobj(obj.Children, 'Tag', sprintf('Body %.0f', ib));
        
        % Update components
        for ic = 1:3
          % Angular
          set( ...
              findobj( ...
                  hc ...
                , 'Tag', sprintf('VAngular %.0f', ic) ...
              ) ...
            , 'XData', obj.Time ...
            , 'YData', obj.VAngular(:,ic,ib) ...
          );
          
        end
        
      end
      
    end
    
    
    function decorateImpl(obj)
      %% DECORATEIMPL
      
      
      
      % First, let parent decorate the basics
      decorateImpl@smms.graphics.mixin.TwistsChart(obj);
      
      % Get axes object
      ax = getAxes(obj);
      
      % Title
      ax.Title.String = 'Angular Twists';
      
      % X-Axis
      
      % Y-Axis
      ax.YLabel.String = sprintf('$ %s / \\mathrm{ rad } \\, \\mathrm{ s }^{ -1 } $', obj.DisplayVariable);
      
      % Tagging
      ax.Tag = 'AngularTwistsChart';
      
    end
    
  end
  
end
