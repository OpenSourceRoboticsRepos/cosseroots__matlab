classdef ( Abstract , Hidden ) Body < viz.mixin.Drawable ...
    & matlab.mixin.SetGet
  %% SHAPE
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Parent to this shape object
    Parent (1, :)
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Body()
      %% BODY
      
      
      
      % Construct object
      obj@viz.mixin.Drawable();
      obj@matlab.mixin.SetGet();
      
    end
    
  end
  
end
