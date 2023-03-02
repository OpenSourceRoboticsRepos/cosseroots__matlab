classdef PIDControl < matlab.System ...
    & smms.system.mixin.ExecTime
  %% PIDCONTROL
  
  
  
  %% PUBLIC PROPERTIES
  properties ( Nontunable )
    
    % Proportional gain
    Kp (:, 1) double = 1.00
    
    % Integral gain
    Ki (:, 1) double = 0.00
    
    % Derivative gain
    Kd (:, 1) double = 0.00
    
    % Sampling rate
    Ts (:, 1) double = 5 * 1e-3
    
  end
  
  
  
  %% PUBLIC DEPENDENT PROPERTIES
  properties ( Dependent )
    
    % Integral time
    Ti (:, 1) double
    
    % Derivative time
    Td (:, 1) double
    
  end
  
  
  
  %% PUBLIC READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    % History of all outputs
    OutputHistory
    
  end
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Access = protected )
    
    % Array of error backtracking for PID components
    ErrorBacktrack
    
    % Step counter
    Counter
    
    % Dimension of input/output
    Dimension
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = PIDControl(varargin)
      %% PIDCONTROL
      
      
      % Sample time: 100 ms
      obj.ExecutionTime = 100 * 1e-3;
      
      setProperties(obj, nargin, varargin{:});
      
    end
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.Ti(obj, ti)
      %% SET.TI
      
      
      release(obj);
      
      if ~isclose(ti, 0)
        ki = obj.Kp ./ ti;
        
      else
        ki = 0;
        
      end
      
      obj.Ki = ki;
      
    end
    
    
    function set.Td(obj, td)
      %% SET.TD
      
      
      
      release(obj);
      
      obj.Kd = obj.Kp * td;
      
    end
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.Ti(obj)
      %% GET.TI
      
      
      
      if ~isclose(obj.Ki, 0)
        ti = obj.Kp ./ obj.Ki;
        
      else
        ti = 0;
        
      end
      
      v = ti;
      
    end
    
    
    function v = get.Td(obj)
      %% GET.TD
      
      
      
      v = obj.Kd ./ obj.Kp;
      
    end
    
  end
  
  
  
  %% PUBLIC ACCESSOR METHODS
  methods
    
    function v = outputHistory(obj)
      %% OUTPUTHISTORY
      
      
      v = obj.OutputHistory(:,1:obj.Counter);
      
    end
    
  end
  
  
  
  %% CONCRETE IMPLEMENTATION METHODS
  methods ( Access = protected )
    
    function setupImpl(obj, e)
      %% SETUPIMPL
      
      
      ne = numel(e);
      obj.Dimension = ne;
      
      obj.Counter = 1;
      obj.ErrorBacktrack = zeros(ne, 3);
      obj.OutputHistory  = zeros(ne, 100);
      
    end
    
    
    function resetImpl(obj)
      %% RESETIMPL
      
      
      ne = obj.Dimension;
      
      obj.Counter = 1;
      obj.ErrorBacktrack = zeros(ne, 3);
      obj.OutputHistory  = zeros(ne, 100);
      
    end
    
    
    function v = stepImpl(obj, e)
      %% STEPIMPL
      
      
      % Quicker access to object variables
      Kp_ = obj.Kp;
      Ki_ = obj.Ki;
      Kd_ = obj.Kd;
      Ts_ = obj.Ts;
      
      % Get backtracking of error to perform integral part
      eb = [ e , obj.ErrorBacktrack(:,[1,2]) ];
      
      % Counter
      cnt = obj.Counter;
      
      % Ensure internal storage is of the right size
      if size(obj.OutputHistory, 2) <= cnt
        obj.OutputHistory = [ obj.OutputHistory , zeros(obj.Dimension, 100) ];
      end
      
      % Calculate PID output
      v = ( Kp_ + Ki_ * Ts_ ./ 2 + Kd_ ./ Ts_ )        .* eb(:,1) + ...
          + ( -Kp_ + Ki_ * Ts_ ./ 2 - 2 * Kd_ ./ Ts_ ) .* eb(:,2) + ...
          + Kd_ ./ Ts_                                 .* eb(:,3) + ...
          + obj.OutputHistory(:,cnt);
      
      % And store current output as previous output
      obj.OutputHistory(:,cnt+1) = v;
      obj.ErrorBacktrack = eb;
      
      % Increase step counter
      obj.Counter = cnt + 1;
      
    end
    
  end
  
end
