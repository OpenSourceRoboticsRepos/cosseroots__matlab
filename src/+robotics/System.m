classdef System < handle ...
    & matlab.mixin.Heterogeneous ...
    & matlab.mixin.ClassInputParser
  %% SYSTEM
  
  
  
  %% PROTECTED READ-ONLY PROPERTIES
  properties ( GetAccess = protected , SetAccess = private )
    
    % Whether object is initialized or not
    Initialized (1, 1) logical = false
    
    % Whether object is used or not
    Dirty (1, 1) logical = false
    
  end
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Execution time of the system object
    ExecTime (1, 1) double = -1
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = System(varargin)
      %% SYSTEM
      
      
      
      [args, pargs, nargs] = robotics.System.parse( ...
          'robotics.System' ...
        , varargin{:} ...
      );
      
      obj@handle();
      obj@matlab.mixin.Heterogeneous();
      obj@matlab.mixin.ClassInputParser();
      
      % Set object properties
      obj.ExecTime = args.ExecTime;
      
    end
    
  end
  
  
  
  %% PUBLIC SYSTEM METHODS
  methods ( Sealed )
    
%     function n = getNumInputs(obj)
%       %% GETNUMINPUTS
%       
%       
%       
%       n = getNumInputsImpl(obj);
%       
%     end
    
    
%     function n = getNumOutputs(obj)
%       %% GETNUMOUTPUTS
%       
%       
%       
%       n = getNumOutputsImpl(obj);
%       
%     end
    
    
%     function n = nargin(obj)
%       %% NARGIN
%       
%       
%       
%       n = getNumInputs(obj);
%       
%     end
    
    
%     function n = nargout(obj)
%       %% NARGOUT
%       
%       
%       
%       n = getNumOutputs(obj);
%       
%     end
    
    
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
    
    
%     function n = getNumInputsImpl(obj)
%       %% GETNUMINPUTSIMPL
%       
%       
%       
%       n = nargin(obj.step);
%       
%     end
    
    
%     function n = getNumOutputsImpl(obj)
%       %% GETNUMOUTPUTSIMPL
%       
%       
%       
%       n = nargout(obj.step);
%       
%     end
    
  end
  
  
  
  %% CONCRETE STATIC METHODS
  methods ( Static , Access = protected )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser@matlab.mixin.ClassInputParser();
      ip.FunctionName = 'robotics.System';
      
      addParameter(ip, 'ExecTime', -1);
      
    end
    
  end

end
