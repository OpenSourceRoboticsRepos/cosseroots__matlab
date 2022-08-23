classdef Controller < robotics.System ...
    & matlab.mixin.ClassInputParser
  %% CONTROLLER
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Controller(varargin)
      %% CONTROLLER
      
      
      
      [args, pargs, nargs] = robotics.controller.Controller.parse( ...
          'robotics.controller.Controller' ...
        , varargin{:} ...
      );
      
      obj@matlab.mixin.ClassInputParser();
      obj@robotics.System(pargs);
      
    end
    
  end
  
  
  
  %% CONCRETE STATIC METHODS
  methods ( Static , Access = protected )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser@matlab.mixin.ClassInputParser();
      ip.FunctionName = 'robotics.controller.Controller';
      
      addParameter(ip, 'StepSize', -1);
      
    end
    
  end
  
  
  
  %% ABSTRACT METHODS
  methods ( Access = protected )
    
    function setupImpl(obj)
      %% Set-up the controller
    end
    
    function resetImpl(obj)
      %% RESET Reset the controller
    end
    
    function varargout = stepImpl(obj, varargin)
      %% STEP Time step the controller
    end
    
  end
  
end
