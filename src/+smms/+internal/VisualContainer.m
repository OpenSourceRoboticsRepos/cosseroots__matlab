classdef ( Abstract ) VisualContainer < handle
  %% VISUALCONTAINER
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    Visual (1, :)
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.Visual(obj, v)
      %% SET.VISUAL
      
      
      
      if ~iscell(v)
        v = {v};
      end
      
      obj.Visual = v;
      
    end
    
  end
  
end
