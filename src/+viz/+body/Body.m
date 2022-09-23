classdef ( Abstract , Hidden ) Body < viz.Object ...
    & viz.mixin.Drawable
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
      obj@viz.Object();
      obj@viz.mixin.Drawable();
      
    end
    
  end
  
end
