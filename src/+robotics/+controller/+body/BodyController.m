classdef BodyController < robotics.controller.Controller
  %% BODYCONTROLLER Control any property of a body
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Set point of controller
    SetPoint (:, 1) double = []
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = BodyController(varargin)
      %% BODYCONTROLLER
      
      
      
      [args, pargs, nargs] = robotics.controller.body.BodyController.parse( ...
          'robotics.controller.body.BodyController' ...
        , varargin{:} ...
      );
      
      obj@robotics.controller.Controller(pargs);
      
      % Set set point structure
      obj.SetPoint = args.SetPoint;
      
    end
    
  end
  
  
  
  %% CONCRETE STATIC METHODS
  methods ( Static , Access = protected )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser@matlab.mixin.ClassInputParser();
      ip.FunctionName = 'robotics.controller.body.BodyController';
      
      addParameter(ip, 'SetPoint', []);
      
    end
    
  end
  
end
