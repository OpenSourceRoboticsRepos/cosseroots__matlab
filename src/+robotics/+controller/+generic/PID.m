classdef PID < robotics.controller.Controller
  %% PID
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Proportional gain
    Kp (1, 1) double
    
    % Integral gain
    Ki (1, 1) double
    
    % Derivative gain
    Kd (1, 1) double
    
    % Sampling rate
    Ts (1, 1) double
    
  end
  
  
  
  %% PUBLIC DEPENDENT PROPERTIES
  properties ( Dependent )
    
    % Integral time
    Ti (1, 1) double
    
    % Derivative time
    Td (1, 1) double
    
  end
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Hidden , SetAccess = protected )
    
    % Error tracker
    Error (:,3) double
    
    % Previous output
    PreviousOutput (:,1) double
    
  end
  
  
  
  %% CONSTRUCTOR
  methods
    
    function obj = PID(varargin)
      %% PID
      
      
      
      narginchk(0, Inf);
      nargoutchk(0, 1);
      
      obj@robotics.controller.Controller();
      
      % Set defaults
      set( ...
          obj ...
        , 'Kp', 1.00 ...
        , 'Ti', 0.00 ...
        , 'Td', 0.00 ...
      );
      
      % Set user-defined properties
      if nargin > 0
        set(obj, varargin{:});
      end
      
    end
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.Ti(obj, ti)
      %% SET.TI
      
      
      
      if ~isclose(ti, 0)
        ki = obj.Kp / ti;
        
      else
        ki = 0;
        
      end
      
      obj.Ki = ki;
      
    end
    
    
    function set.Td(obj, td)
      %% SET.TD
      
      
      
      obj.Kd = obj.Kp * td;
      
    end
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.Ti(obj)
      %% GET.TI
      
      
      
      if ~isclose(obj.Ki, 0)
        ti = obj.Kp / obj.Ki;
        
      else
        ti = 0;
        
      end
      
      v = ti;
      
    end
    
    
    function v = get.Td(obj)
      %% GET.TD
      
      
      
      v = obj.Kd / obj.Kp;
      
    end
    
  end
  
  
  
  %% CONTROLLER METHODS
  methods ( Access = protected )
    
    function setupImpl(obj, e, options)
      %% SETUPIMPL
      
      
      
      obj.Error           = zeros(numel(e), 3);
      obj.PreviousOutput  = zeros(numel(e), 1);
      obj.Ts              = options.StepSize;
      
    end
    
    
    function resetImpl(obj)
      %% RESETIMPL
      
      
      
      obj.Error          = 0 .* obj.Error;
      obj.PreviousOutput = 0 .* obj.PreviousOutput;
      
    end
    
    
    function v = stepImpl(obj, e, options)
      %% STEPIMPL
      %
      % STEPIMPL(OBJ, E)
      %
      % Inputs:
      %
      %   OBJ           Controller object
      %
      %   E             Control error between actual and desired values.
      
      
      
      % Quicker access to object variables
      Kp_ = obj.Kp;
      Ki_ = obj.Ki;
      Kd_ = obj.Kd;
      Ts_  = obj.Ts;
      
      % Shift errors
      obj.Error = [ e , obj.Error(:,[1,2]) ];
      
      % Calculate PID output
      v = ( Kp_ + Ki_ * Ts_ / 2 + Kd_ / Ts_ )        * obj.Error(:,1) + ...
          + ( -Kp_ + Ki_ * Ts_ / 2 - 2 * Kd_ / Ts_ ) * obj.Error(:,2) + ...
          + Kd_ / Ts_                                * obj.Error(:,3) + ...
          + obj.PreviousOutput;
      
      % And store current output as previous output
      obj.PreviousOutput = v;
      
    end
    
  end
  
end
