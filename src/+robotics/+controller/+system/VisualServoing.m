classdef VisualServoing < robotics.controller.system.SystemController
  %% VISUALSERVOING
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Visual servoing scaling factor
    Lambda (1, 1) double = 1.0
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = VisualServoing(varargin)
      %% VISUALSERVOING
      
      
      
      [args, pargs, nargs] = robotics.controller.system.VisualServoing.parse( ...
          'robotics.controller.system.VisualServoing' ...
        , varargin{:} ...
      );
      
      % Call parent constructor
      obj@robotics.controller.system.SystemController(pargs);
      
      % Set object properties
      obj.Lambda = args.Lambda;
      
    end
    
  end
  
  
  
  %% CONTROLLER METHODS
  methods
    
  end
  
  
  
  %% CONCRETE STATIC METHODS
  methods ( Static , Access = protected )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser@matlab.mixin.ClassInputParser();
      ip.FunctionName = 'robotics.controller.system.VisualServoing';
      
      % Parameters
      addParameter(ip, 'Lambda', 0.1);
      
    end
    
  end
  
end
