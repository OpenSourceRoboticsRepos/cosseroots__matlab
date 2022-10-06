classdef ( Abstract , Hidden ) Body < handle
  %% BODY
  
  
  
  %% PUBLIC READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    Name (1,:) char
    
  end
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Access = protected )
    
    IsSetup (1,1) logical = false
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Body(varargin)
      %% BODY
      
      
      
      obj@handle();
      
      obj.IsSetup = false;
      
    end
    
  end
  
  
  
  %% PUBLIC FINAL METHODS
  methods ( Sealed )
    
    function setup(obj)
      %% SETUP
      
      
      
      if ~obj.IsSetup
        setupImpl(obj);
        
        obj.IsSetup = true;
        
      end
      
    end
    
    
    function reset(obj)
      %% RESET
      
      
      
      resetImpl(obj);
      obj.IsSetup = false;
      
    end
    
  end
  
  
  
  %% PROTECTED FINAL METHODS
  methods
    
    function init(obj)
      %% INIT
      
      
      
      initImpl(obj);
      
    end
    
  end
  
  
  
  %% ABSTRACT PROTECTED METHODS
  methods ( Access = protected )
    
    function varargout = setupImpl(obj, varargin)
      %% SETUPIMPL
    end
    
    
    function varargout = resetImpl(obj, varargin)
      %% RESETIMPL
    end
    
    function initImpl(obj)
      %% INITIMPL
    end
    
  end
  
end
