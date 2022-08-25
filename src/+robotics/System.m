classdef System < handle ...
    & matlab.mixin.SetGet
  %% SYSTEM
  
  
  
  %% PROTECTED READ-ONLY PROPERTIES
  properties ( GetAccess = protected , SetAccess = private )
    
    % Whether object is initialized or not
    Initialized (1, 1) logical
    
    % Whether object is used or not
    Dirty (1, 1) logical
    
  end
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Execution time of the system object
    ExecTime (1, 1) double
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = System(varargin)
      %% SYSTEM
      
      
      
      % Construct object
      obj@handle();
      obj@matlab.mixin.SetGet();
      
      % Set defaults
      set( ...
          obj ...
        , 'ExecTime', -1 ...
        , 'Initialized', false ...
        , 'Dirty', false ...
      );
      
      % Set user-defined properties
      if nargin > 0
        set(obj, varargin{:});
      end
      
    end
    
  end
  
  
  
  %% PUBLIC SYSTEM METHODS
  methods ( Sealed )
    
    function setup(obj, varargin)
      %% SETUP
      
      
      
      setupImpl(obj, varargin{:});
      obj.Initialized = true;
      
    end
    
    
    function reset(obj)
      %% RESET
      
      
      
      % If object was used
      if obj.Dirty
        resetImpl(obj);
        
      end
      
    end
    
    
    function varargout = step(obj, varargin)
      %% STEP
      
      
      
      % If object not initialized, initialize it
      if ~obj.Initialized
        setup(obj, varargin{:});
        reset(obj);
        
      end
      
      % Mark object as dirty i.e., that it was called
      obj.Dirty = true;
      
      % Step the object
      [varargout{1:nargout}] = stepImpl(obj, varargin{:});
      
    end
    
  end
  
  
  
  %% PROTECTED SYSTEM METHODS
  methods ( Access = protected )
    
    function setupImpl(obj, varargin)
      %% SETUPIMPL
    end
    
    
    function resetImpl(obj)
      %% RESETIMPL
    end
    
    
    function varargout = stepImpl(obj, varargin)
      %% STEPIMPL
    end
    
  end

end
