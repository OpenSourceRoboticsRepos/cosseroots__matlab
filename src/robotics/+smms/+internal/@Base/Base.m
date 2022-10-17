classdef ( Abstract , Hidden ) Base < smms.internal.InternalAccess
  %% BASE
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    Visual (1, :)
    
  end
  
  
  
  %% PUBLIC READ-ONLY PROPERTIES
  properties ( SetAccess = {?smms.internal.InternalAccess} )
    
    Name (1, :) {mustBeText(Name)} = ''
    
  end
  
  
  
  %% INTERNAL CACHING PROPERTIES
  properties ( SetAccess = {?smms.internal.InternalAccess} )
    
  end
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Access = private )
    
    IsSetup (1, 1) logical = false
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.Name(obj, v)
      %% SET.NAME
      
      
      
      obj.Name = convertStringsToChars(v);
      
    end
    
    
    function set.Visual(obj, v)
      %% SET.VISUAL
      
      
      
      if ~iscell(v)
        v = {v};
      end
      
      obj.Visual = v;
      
    end
    
  end
  
  
  
  %% PUBLIC FINAL METHODS
  methods ( Sealed )
    
    setup(obj)
    %% SETUP
    
    
    reset(obj)
    %% RESET
    
  end
  
  
  
  %% PROTECTED FINAL METHODS
  methods ( Sealed , Access = {?smms.internal.InternalAccess} )
    
    setProperties(obj, nargs, varargin)
    %% SETPROPERTIES
    %
    % SETPROPERTIES(OBJ, NARGS, NAME1, VALUE1, ...) provides the name-value
    % pair inputs to the System object™ constructor. Use this syntax if every
    % input must specify both name and value.
    %
    % SETPROPERTIES(OBJ, NARGS, ARG1, ..., ARGN, PROPNAME1, ..., PROPNAMEN)
    % provides the value-only inputs, which you can follow with the name-value
    % pair inputs to the System object during object construction. Use this
    % syntax if you want to allow users to specify one or more inputs by their
    % values only.
      
  end
  
  
  
  %% ABSTRACT PROTECTED METHODS
  methods ( Access = protected )
    
    function varargout = setupImpl(~, varargin)
      %% SETUPIMPL
    end
    
    
    function varargout = resetImpl(~, varargin)
      %% RESETIMPL
    end
    
  end
  
end
