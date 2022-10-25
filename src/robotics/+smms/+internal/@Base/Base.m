classdef ( Abstract ) Base < smms.internal.InternalAccess
  %% BASE
  
  
  
  %% INTERNAL OBJECT PROPERTIES
  properties ( Access = private )
    
    % Structure of flags of object's state
    Flags = struct( ...
        'IsSetup', false ...
      , 'InUse'  , false ...
    )
    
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
    
    function setup(obj)
      %% SETUP
      
      
      % If object wasn't in use, we will release it
      if ~flagged(obj, 'InUse')
        release(obj);
      end
      
      % Call user-defined setup implementation
      setupImpl(obj);
      
      % Mark object as set-up
      flag(obj, 'IsSetup');
      
    end
    
    
    function reset(obj)
      %% RESET
      
      
      % Reset object only if it has been used
      if flagged(obj, 'InUse')
        resetImpl(obj);
      end
      
    end
    
    
    function release(obj)
      %% RELEASE
      
      
      % Call release function
      if flagged(obj, 'InUse')
        releaseImpl(obj);
      end
      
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
      
  end
  
  
  
  %% BASE CLASS INTERNAL METHODS
  methods ( Access = private )
    
    function flag(obj, k)
      %% FLAG
      
      
      obj.Flags.(k) = true;
      
    end
    
    
    function unflag(obj, k)
      %% UNFLAG
      
      
      obj.Flags.(k) = false;
      
    end
    
    
    function f = flagged(obj, k)
      %% FLAGGED
      
      
      f = obj.Flags.(k);
      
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
