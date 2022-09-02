classdef ( Abstract ) Shape < viz.Drawable ...
    & matlab.mixin.SetGet
  %% SHAPE
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Parent to this shape object
    Parent (1, :)
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Shape()
      %% SHAPE
      
      
      
      % Construct object
      obj@viz.Drawable();
      obj@matlab.mixin.SetGet();
      
    end
    
  end
  
end
