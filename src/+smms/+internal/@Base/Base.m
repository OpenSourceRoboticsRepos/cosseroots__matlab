classdef ( Abstract ) Base < smms.internal.InternalAccess ...
    & smms.mixin.Flaggable
  %% BASE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Base()
      %% BASE
      
      
      obj@smms.internal.InternalAccess();
      obj@smms.mixin.Flaggable('IsSetup', 'InUse');
      
    end
    
  end
  
  
  
  %% PUBLIC METHODS
  methods
    
    function delete(obj)
      %% DELETE
      
      
      % Deleting an algorithm object is equal to releaseing it
      release(obj);
      
    end
    
  end
  
  
  
  %% PUBLIC FINAL METHODS
  methods ( Sealed )
    
    function setup(obj, varargin)
      %% SETUP
      
      
      % If the algorithm object is in NOT in use (object was just created or was
      % released)
      if ~isLocked(obj)
        % Relase object
        release(obj);
        
        % Call one-time setup procedures
        setupImpl(obj, varargin{:});
        
        % Lock object to prevent further changes
        lock(obj);
        
        % Finally, reset object
        reset(obj);
        
      end
      
    end
    
    
    function reset(obj)
      %% RESET
      
      
      % Reset object only if it has been used
      if isLocked(obj)
        resetImpl(obj);
      end
      
    end
    
    
    function release(obj)
      %% RELEASE
      
      
      % Call release function
      if isLocked(obj)
        releaseImpl(obj);
        
        unlock(obj);
        
      end
      
    end
    
    
    function f = isLocked(obj)
      %% ISLOCKED
      
      
      f = isFlagged(obj, 'IsLocked');
      
    end
    
  end
  
  
  
  %% PROTECTED FINAL METHODS
  methods ( Sealed , Access = {?smms.internal.InternalAccess} )
    
    setProperties(obj, nargs, varargin)
    %% SETPROPERTIES
    %
    % SETPROPERTIES(OBJ, NARGS, NAME1, VALUE1, ...) provides the name-value pair
    % inputs to the algorithm object's constructor. Use this syntax if every
    % input must specify both name and value.
    %
    % SETPROPERTIES(OBJ, NARGS, ARG1, ..., ARGN, PROPNAME1, ..., PROPNAMEN)
    % provides the value-only inputs, which you can follow with the name-value
    % pair inputs to the algorithm object during object construction. Use this
    % syntax if you want to allow users to specify one or more inputs by their
    % values only.
    
    
    function lock(obj)
      %% LOCK
      
      
      flag(obj, 'IsLocked');
      
    end
    
    
    function unlock(obj)
      %% UNLOCK
      
      
      unflag(obj, 'IsLocked');
      
    end
      
  end
  
  
  
  %% INTERNAL METHODS
  methods ( Access = protected )
    
    function releaseImpl(~)
      %% RELEASEIMPL
      
      
    end
    
    
    function resetImpl(~)
      %% RESETIMPL
      
      
    end
    
    
    function setupImpl(~, varargin)
      %% SETUPIMPL
      
      
    end
    
  end
  
end
