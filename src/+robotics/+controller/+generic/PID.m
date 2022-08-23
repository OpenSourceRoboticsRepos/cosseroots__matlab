classdef PID < robotics.controller.Controller
  %% PID
  
  
  
  %% PUBLIC PROPERTIES
  properties ( SetAccess = immutable )
    
    % Proportional gain
    Kp (1, 1) double = 1.0
    
    % Integral time
    Ti (1, 1) double = 0.0
    
    % Derivative time
    Td (1, 1) double = 0.0
    
    % Integral gain
    Ki (1, 1) double = 0.0
    
    % Derivative gain
    Kd (1, 1) double = 0.0
    
    % Filter time constant
    Tf (1, 1) double = 0.1
    
  end
  
  
  
  %% INTERNAL PROPERTIES
  properties ( SetAccess = protected )
    
    % Error tracker
    Error (:,3) double = zeros(0, 3)
    
    % Previous output
    PreviousOutput (:,1) double = zeros(0, 1)
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = PID(varargin)
      %% PID
      
      
      
      narginchk(0, Inf);
      nargoutchk(0, 1);
      
      [args, pargs, nargs] = robotics.controller.generic.PID.parse( ...
          'robotics.controller.generic.PID' ...
        , varargin{:} ...
      );
      
      obj@robotics.controller.Controller(pargs);
      
      % Controller constants
      obj.Kp = args.Kp;
      
      % Time constants
      obj.Ti = args.Ti;
      obj.Td = args.Td;
      obj.Tf = args.Tf;
      
      % Mathematical constants
      if ~isclose(obj.Ti, 0)
        obj.Ki = obj.Kp / obj.Ti;
      end
      if ~isclose(obj.Td, 0)
        obj.Kd = obj.Kp / obj.Td;
      end
      
    end
    
  end
  
  
  
  %% CONTROLLER METHODS
  methods
    
    function setup(obj)
      %% SETUP
      
      
      
      setup@robotics.controller.Controller(obj);
      
    end
    
    
    function reset(obj)
      %% RESET
      
      
      
      reset@robotics.controller.Controller(obj);
      
      obj.Error          = zeros(0, 3);
      obj.PreviousOutput = zeros(0, 1);
      
    end
    
    
    function v = step(obj, e, options)
      %% STEP
      %
      % STEP(OBJ, E, EDOT)
      %
      % Inputs:
      %
      %   OBJ           Controller object
      %
      %   E             Control error between actual and desired values.
      %
      %   EDOT          Derivative of control error.
      
      
      
      % Ensure size of error history is of the correct size
      if size(obj.Error, 1) == 0
        obj.Error          = zeros(numel(e), 3);
        obj.PreviousOutput = zeros(numel(e), 1);
      end
      
      % Quicker access to object variables
      Kp_ = obj.Kp;
      Ki_ = obj.Ki;
      Kd_ = obj.Kd;
      Ts = options.StepSize;
      
      % Shift errors
      obj.Error = [ e , obj.Error(:,[1,2]) ];
      
      % Calculate PID output
      v = ( Kp_ + Ki_ * Ts / 2 + Kd_ / Ts )        * obj.Error(:,1) + ...
          + ( -Kp_ + Ki_ * Ts / 2 - 2 * Kd_ / Ts ) * obj.Error(:,2) + ...
          + Kd_ / Ts                               * obj.Error(:,3) + ...
          + obj.PreviousOutput;
      
      % And store current output as previous output
      obj.PreviousOutput = v;
      
    end
    
  end
  
  
  
  %% CONCRETE STATIC METHODS
  methods ( Static , Access = protected )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = matlab.mixin.ClassInputParser.inputParser();
      ip.FunctionName = 'robotics.controller.generic.PID';
      
      addParameter(ip, 'Kp', 1.0);
      addParameter(ip, 'Ti', 0.0);
      addParameter(ip, 'Td', 0.0);
      addParameter(ip, 'Tf', 0.1);
      
    end
    
  end
  
end
