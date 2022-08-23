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
    
    function setup(obj)
      %% SETUP
      
      
      
      setup@robotics.controller.system.SystemController(obj);
      
    end
    
    
    function reset(obj)
      %% RESET
      
      
      
      reset@robotics.controller.system.SystemController(obj);
      
    end
    
    
    function step(obj, mdl, t, q, options)
      %% STEP Perform a single control step calculation
      %
      % FEXT = STEP(OBJ, MDL, T, Q) calculates external forces FEXT on all
      % bodies as per the controller's control law
      %
      % Inputs:
      %
      %   OBJ               Controller object.
      %
      %   MDL               System model object.
      %
      %   T                 Current time
      %
      %   Q                 Model state with fields
      %                       q       Px1
      %                       qdot    Vx1
      %                       qddot   Ax1
      
      
      
    end
    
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
