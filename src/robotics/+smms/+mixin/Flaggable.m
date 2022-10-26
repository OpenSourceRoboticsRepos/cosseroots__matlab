classdef ( Abstract ) Flaggable < handle
  %% FLAGGABLE
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Access = private )
    
    Flags (1, 1) struct = struct()
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Flaggable(varargin)
      %% FLAGGABLE
      
      
      obj@handle();
      
      % Initialize flags
      for iarg = 1:nargin
        obj.Flags.(varargin{iarg}) = false;
      end
      
    end
    
  end
  
  
  
  %% FLAGGING METHODS
  methods ( Sealed )
    
    function f = flagged(obj, k)
      %% FLAGGED
      
      
      f = isFlagged(obj, k);
      
    end
    
    
    function f = isFlagged(obj, k)
      %% ISFLAGGED
      
      
      f = false;
      
      if isfield(obj.Flags, k)
        f = obj.Flags.(k);
      end
      
    end
    
    
    function flag(obj, k)
      %% FLAG
      
      
      obj.Flags.(k) = true;
      
    end
    
    
    function unflag(obj, k)
      %% UNFLAG
      
      
      obj.Flags.(k) = false;
      
    end
    
  end
  
end
