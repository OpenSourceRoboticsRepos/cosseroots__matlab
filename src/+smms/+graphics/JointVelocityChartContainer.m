classdef JointVelocityChartContainer < smms.graphics.mixin.TimeseriesChartContainer
  %% JOINTVELOCITYCHARTCONTAINER
  %
  % JOINTVELOCITYCHARTCONTAINER(T, QDOT)
  %
  % Inputs:
  %
  %   T                       Nx1 array of time values.
  %
  %   QDOT                    NxV array of joint velocity values over time.
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    Qdot (:, :) double
    
  end
  
  
  
  %% DEPENDENT READ-ONLY PROPERTIES
  properties ( Dependent , SetAccess = protected )
    
    % Number of generalized coordinates
    NumQdot (1, 1) double
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.NumQdot(obj)
      %% GET.NUMQ
      
      
      
      v = size(obj.Qdot, 2);
      
    end
    
  end
  
  
  
  %% CONCRETE GRAPHICS METHODS
  methods ( Access = protected )
    
    function setupImpl(obj)
      %% SETUPIMPL
      
      
      
      setupImpl@smms.graphics.mixin.TimeseriesChartContainer(obj);
      
      % Need to know how much Q to plot
      nq = obj.NumQdot;
      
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
          , obj.Time, obj.Qdot(:,iq) ...
          , 'DisplayName' , sprintf('$ \\dot{ q }_{ %.0f } $', iq) ...
          , 'LineStyle'   , '-' ...
          , 'Tag'         , [ 'qdot' , num2str(iq) ] ...
        );
        
      end
      
      ax.Tag = 'JointVelocityChartContainer';
      
    end
    
    
    function updateImpl(obj)
      %% UPDATEIMPL
      
      
      
      nq = obj.NumQdot;
      for iq = 1:nq
        set( ...
            obj.Children(iq) ...
          , 'XData' , obj.Time ...
          , 'YData' , obj.Qdot(:,iq) ...
        );
        
      end
      
    end
    
    
    function decorateImpl(obj)
      %% DECORATEIMPL
      
      
      
      % Parent's decoration
      decorateImpl@smms.graphics.mixin.TimeseriesChartContainer(obj);
      
      % Our decoration
      ax = getAxes(obj);
      ax.Title.String      = 'Joint velocities';
      ax.Title.Interpreter = 'latex';
      ax.Title.FontSize    = 14;
      ax.YLabel.String     = '$ \dot{ q }_{ i } / \mathrm{ s }^{ -1 } $';
      
    end
    
  end
  
end
