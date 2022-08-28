classdef Shape < handle ...
    & matlab.mixin.Drawable ...
    & matlab.mixin.SetGet
  %% SHAPE
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Scaling factor used in visualization
    Scale (1, 1) double = 1;
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Shape()
      %% SHAPE
      
      
      
      obj@handle();
      obj@matlab.mixin.Drawable();
      obj@matlab.mixin.SetGet();
      
    end
    
  end
  
end

