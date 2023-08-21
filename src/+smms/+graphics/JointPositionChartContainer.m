classdef JointPositionChartContainer < smms.graphics.mixin.TimeseriesChartContainer
  %% JOINTPOSITIONCHARTCONTAINER
  %
  % JOINTPOSITIONCHARTCONTAINER(T, Q)
  %
  % Inputs:
  %
  %   T                       Nx1 array of time values.
  %
  %   Q                       NxV array of joint position values over time.
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    Q (:, :) double
    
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
      
      
      
      v = size(obj.Q, 2);
      
    end
    
  end
  
  
  
  %% CONCRETE GRAPHICS METHODS
  methods ( Access = protected )
    
    function setupImpl(obj)
      %% SETUPIMPL
      
      
      
      setupImpl@smms.graphics.mixin.TimeseriesChartContainer(obj);
      
      % Need to know how much Q to plot
      nq = obj.NumQ;
      
      % Initialize children
      obj.Children = gobjects(nq, 1);
      
      % Get axes object
      ax = getAxes(obj);
      oldhold = ishold(ax);
      if ~oldhold
        hold(ax, 'on');
        coHold = onCleanup(@() hold(ax, 'off'));
      end
      
      % Loop over all coordinates to plot
      for iq = 1:nq
        obj.Children(iq) = plot ( ...
            ax ...
          , obj.Time, obj.Q(:,iq) ...
          , 'DisplayName' , sprintf('$ { q }_{ %.0f } $', iq) ...
          , 'LineStyle'   , '-' ...
          , 'Tag'         , [ 'q' , num2str(iq) ] ...
        );
        
      end
      
      ax.Tag = 'JointPositionChartContainer';
      
    end
    
    
    function updateImpl(obj)
      %% UPDATEIMPL
      
      
      
      nq = obj.NumQ;
      for iq = 1:nq
        set( ...
            obj.Children(iq) ...
          , 'XData' , obj.Time ...
          , 'YData' , obj.Q(:,iq) ...
        );
        
      end
      
    end
    
    
    function decorateImpl(obj)
      %% DECORATEIMPL
      
      
      
      % Parent's decoration
      decorateImpl@smms.graphics.mixin.TimeseriesChartContainer(obj);
      
      % Our decoration
      ax = getAxes(obj);
      ax.Title.String      = 'Joint positions';
      ax.Title.Interpreter = 'latex';
      ax.Title.FontSize    = 14;
      ax.YLabel.String     = '$ q_{ i } / \cdot $';
      
    end
    
  end
  
end
