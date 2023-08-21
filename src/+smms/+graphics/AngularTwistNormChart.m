classdef AngularTwistNormChart < smms.graphics.mixin.TwistChart
  %% ANGULARTWISTNORMCHART
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Display variable for legend
    DisplayVariable (1, :) char = '\Vert \Omega \Vert'
    
  end
  
  
  
  %% CONCRETE CHART METHODS
  methods ( Access = protected )
    
    function setupImpl(obj)
      %% SETUPIMPL
      
      
      
      % Call parent's setup method
      setupImpl@smms.graphics.mixin.TwistChart(obj);
      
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
          , obj.Time, vecnorm(obj.VAngular(:,:,ib), 2, 2) ...
          , 'LineStyle'   , '-' ...
          , 'DisplayName' , sprintf('Body $ %0.f $', ib) ...
          , 'Tag'         , sprintf('Body %.0f', ib) ...
        );
        
      end
      
    end
    
    
    function updateImpl(obj)
      %% UPDATEIMPL
      
      
      
      % Call parent's update method
      updateImpl@smms.graphics.mixin.TwistChart(obj);
      
      % Loop over each body
      nb = obj.NumBody;
      for ib = 1:nb
        % Update
        set( ...
            findobj( ...
                obj.Children ...
              , 'Tag', sprintf('Body %.0f', ib) ...
            ) ...
          , 'XData', obj.Time ...
          , 'YData', vecnorm(obj.VAngular(:,:,ib), 2, 2) ...
        );
          
      end
      
    end
    
    
    function decorateImpl(obj)
      %% DECORATEIMPL
      
      
      
      decorateImpl@smms.graphics.mixin.TwistChart(obj);
      
      ax = getAxes(obj);
      ax.Title.Interpreter  = 'latex';
      ax.Title.String       = 'Angular twist norm';
      ax.Title.FontSize     = 14;
      ax.YLabel.Interpreter = 'latex';
      ax.YLabel.String      = sprintf('Norm $ %s / \\mathrm{ rad } \\, \\mathrm{ s }^{ -1 } $', obj.DisplayVariable);
      
    end
    
  end
  
end
