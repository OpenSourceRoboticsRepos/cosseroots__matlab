classdef JointStateChartContainer < smms.graphics.TimeseriesChartContainer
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
          smms.graphics.JointPositionChartContainer(nexttile(hl), 'Time', obj.Time, 'Q', obj.Q) ...
        , smms.graphics.JointVelocityChartContainer(nexttile(hl), 'Time', obj.Time, 'Qdot', obj.Qdot) ...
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
      
      
      
      decorate(obj.Children(1));
      decorate(obj.Children(2));
      
    end
    
  end
  
end
