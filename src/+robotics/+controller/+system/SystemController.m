classdef SystemController < robotics.controller.Controller
  %% SYSTEMCONTROLLER
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = SystemController(varargin)
      %% SYSTEMCONTROLLER
      
      
      
      [args, pargs, nargs] = robotics.controller.system.SystemController.parse( ...
          'robotics.controller.system.SystemController' ...
        , varargin{:} ...
      );
      
      obj@robotics.controller.Controller(pargs);
      
    end
    
  end
  
  
  
  %% CONCRETE STATIC METHODS
  methods ( Static , Access = protected )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser@matlab.mixin.ClassInputParser();
      ip.FunctionName = 'robotics.controller.system.SystemController';
      
    end
    
  end
  
end
