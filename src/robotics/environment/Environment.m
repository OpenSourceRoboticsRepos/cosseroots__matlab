classdef Environment < matlab.System ...
    & smms.mixin.Parentable
  %% ENVIRONMENT
  
  
  
  %% NONTUNABLE INTERNAL PROPERTIES
  properties ( Nontunable, Access = {?smms.internal.InternalAccess} )
    
    StepSize (1, 1) double
    
  end
  
  
  
  %% CONCRETE IMPLEMENTATION METHODS
  methods ( Access = protected )
    
    function setupImpl(obj)
      %% SETUPIMPL
      
      
      p = parent(obj);
      obj.StepSize = p.StepSize;
      
    end
    
    
    function resetImpl(~)
      %% RESETIMPL
    end
    
    
    function Fext = stepImpl(obj, t, ~, ~)
      %% STEPIMPL
      %
      % STEPIMPL(OBJ, T, Q, QDOT)
      
      
      Fext = zeros(6, obj.Parent.Tree.NumBody, numel(t));
      
    end
    
  end
  
end
