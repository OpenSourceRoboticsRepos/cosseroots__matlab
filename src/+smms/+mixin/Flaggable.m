classdef ( Abstract ) Flaggable < handle
  %% FLAGGABLE
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Access = private )
    
    Flags (2,:) cell = cell(2, 0);
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Flaggable(varargin)
      %% FLAGGABLE
      
      
      obj@handle();
      
      % Initialize flags
      obj.Flags = cat(1, varargin, num2cell(false(1, nargin)));
      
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
      
      ind = find(strcmp(k, obj.Flags(1,:)), 1, 'first');
      if ~isempty(ind)
        f = obj.Flags{2,ind};
      end
      
    end
    
    
    function flag(obj, k)
      %% FLAG
      
      
      ind = find(strcmp(k, obj.Flags), 1, 'first');
      if isempty(ind)
        obj.Flags = cat(2, obj.Flags, { k ; false });
        ind = size(obj.Flags, 2);
      end
      
      obj.Flags{2,ind} = true;
      
    end
    
    
    function unflag(obj, k)
      %% UNFLAG
      
      
      ind = find(strcmp(k, obj.Flags), 1, 'first');
      if isempty(ind)
        obj.Flags = cat(2, obj.Flags, { k ; false });
        ind = size(obj.Flags, 2);
      end
      
      obj.Flags{2,ind} = false;
      
    end
    
  end
  
end
