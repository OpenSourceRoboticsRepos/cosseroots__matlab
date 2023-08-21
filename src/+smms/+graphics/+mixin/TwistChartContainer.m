classdef ( Abstract ) TwistChartContainer < smms.graphics.mixin.TimeseriesChartContainer
  %% TWISTCHARTCONTAINER
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Twist of bodies
    V (:, 6, :) double
    
    
  end
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Access = protected )
    
    % 
    AngularName (1,: ) char = '\Omega'
    LinearName  (1, :) char = 'V'
    
  end
  
  
  
  %% READ-ONLY DEPENDENT PROPERTIES
  properties ( Dependent , Access = protected )
    
    % Number of bodies
    NumBody   (1, 1) double
    VLinear   (:, 3, :) double
    VAngular  (:, 3, :) double
  
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.NumBody(obj)
      %% GET.NUMBODY
      
      
      
      v = size(obj.V, 3);
      
    end
    
    
    function v = get.VAngular(obj)
      %% GET.VANGULAR
      
      
      
      v = obj.V(:,1:3,:);
      
    end
    
    
    function v = get.VLinear(obj)
      %% GET.VLINEAR
      
      
      
      v = obj.V(:,4:6,:);
      
    end
    
  end
  
end
