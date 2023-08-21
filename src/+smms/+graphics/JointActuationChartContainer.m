classdef JointActuationChartContainer < smms.graphics.mixin.TimeseriesChartContainer
  %% JOINTACTUATIONCHARTCONTAINER
  %
  % JOINTACTUATIONCHARTCONTAINER(T, TAU)
  %
  % Inputs:
  %
  %   T                       Nx1 array of time values.
  %
  %   TAU                     NxV array of joint actuation values over time.
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    Tau (:, :) double
    
  end
  
  
  
  %% DEPENDENT READ-ONLY PROPERTIES
  properties ( Dependent , SetAccess = protected )
    
    % Number of generalized coordinates
    NumTau (1, 1) double
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.NumTau(obj)
      %% GET.NUMQ
      
      
      
      v = size(obj.Tau, 2);
      
    end
    
  end
  
  
  
  %% CONCRETE GRAPHICS METHODS
  methods ( Access = protected )
    
    function setupImpl(obj)
      %% SETUPIMPL
      
      
      
      setupImpl@smms.graphics.mixin.TimeseriesChartContainer(obj);
      
      % Need to know how much Q to plot
      nq = obj.NumTau;
      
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
          , obj.Time, obj.Tau(:,iq) ...
          , 'DisplayName' , sprintf('$ { \\tau } _{ %.0f } $', iq) ...
          , 'LineStyle'   , '-' ...
          , 'Tag'         , [ 'tau' , num2str(iq) ] ...
        );
        
      end
      
      ax.Tag = 'JointActuationChartContainer';
      
    end
    
    
    function updateImpl(obj)
      %% UPDATEIMPL
      
      
      
      nq = obj.NumTau;
      for iq = 1:nq
        set( ...
            obj.Children(iq) ...
          , 'XData' , obj.Time ...
          , 'YData' , obj.Tau(:,iq) ...
        );
        
      end
      
    end
    
    
    function decorateImpl(obj)
      %% DECORATEIMPL
      
      
      
      % Parent's decoration
      decorateImpl@smms.graphics.mixin.TimeseriesChartContainer(obj);
      
      % Our decoration
      ax = getAxes(obj);
      ax.Title.String      = 'Joint actuations';
      ax.Title.Interpreter = 'latex';
      ax.Title.FontSize    = 14;
      ax.YLabel.String     = '$ \tau_{ i } / \mathrm{ s }^{ - 1 } $';
      
    end
    
  end
  
end
