classdef Geometry < handle ...
    & matlab.mixin.Identifiable ...
    & matlab.mixin.Drawable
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
      obj@matlab.mixin.Drawable();
      
    end
    
  end
  
end

