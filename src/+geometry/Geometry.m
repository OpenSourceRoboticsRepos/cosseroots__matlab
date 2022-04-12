classdef Geometry < handle ...
    & matlab.mixin.Identifiable
  %% GEOMETRY
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Scaling factor used in visualization
    Scale (1, 1) double = 1;
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Geometry()
      %% GEOMETRY
      
      
      
      obj@handle();
      obj@matlab.mixin.Identifiable();
      
    end
    
  end
  
end

