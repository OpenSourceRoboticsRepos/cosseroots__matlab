classdef Controller < handle ...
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
      
      obj@handle();
      obj@matlab.mixin.ClassInputParser();
      
    end
    
  end
  
  
  
  %% CONCRETE STATIC METHODS
  methods ( Static , Access = protected )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser@matlab.mixin.ClassInputParser();
      ip.FunctionName = 'robotics.controller.Controller';
      
    end
    
  end
  
  
  
  %% ABSTRACT METHODS
  methods
    
    function setup(obj)
      %% Set-up the controller
    end
    
    function reset(obj)
      %% RESET Reset the controller
    end
    
    function varargout = step(obj, varargin)
      %% STEP Time step the controller
    end
    
  end
  
end
