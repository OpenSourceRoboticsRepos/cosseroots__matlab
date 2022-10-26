classdef ( Abstract ) Parentable < smms.internal.InternalAccess
  %% PARENTABLE
  
  
  
  %% SMMS INTERNAL PROPERTIES
  properties ( SetAccess = {?smms.internal.InternalAccess} )
    
    Parent
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.Parent(obj, v)
      %% SET.PARENT
      
      
      preSetParentImpl(obj);
      obj.Parent = v;
      postSetParentImpl(obj);
      
    end
    
  end
  
  
  
  %% INTERNAL CALLBACK METHODS
  methods ( Access = protected )
    
    function preSetParentImpl(obj)
      %% PRESETPARENTIMPL
      
      
    end
    
    
    function postSetParentImpl(obj)
      %% POSTSETPARENTIMPL
      
      
    end
    
  end
  
end
