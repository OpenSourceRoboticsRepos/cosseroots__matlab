classdef PIDControl < matlab.System ...
    & smms.system.mixin.ExecTime
  %% PIDCONTROL Time-discrete PID controller
  %
  % OBJ = PIDCONTROL() creates a P-controller object in a discrete-time
  % environment.
  %
  % PIDCONTROL(Name, Value) allows setting different properties
  %
  % Authors:
  %   Philipp Tempel <philipp.tempel@ls2n.fr>
  
  
  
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
    
    % Width of filter window
    N = 5;
    
    % Initial output of controller
    InitialIntegrator (:,1) double
    
  end
  
  
  
  %% PUBLIC DEPENDENT PROPERTIES
  properties ( Dependent )
    
    % Integral time
    Ti (:, 1) double
    
    % Derivative time
    Td (:, 1) double
    
  end
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Access = protected )
    
    A1
    A2
    A3
    
    A1d
    A2d
    A3d
    
    FD0
    FD1
    
    D0
    D1
    
    Tau
    Alpha
    
    % Dimension of input/output
    Dimension
    
  end
  
  
  
  %% DISCRETE STATE PROPERTIES
  properties ( DiscreteState )
    
    % Array of error backtracking for PID components
    ErrorBacktrack
    % Array of output backtracking for PID components
    OutputBacktrack
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = PIDControl(varargin)
      %% PIDCONTROL
      
            
      setProperties(obj, nargin, varargin{:});
      
    end
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.Ti(obj, ti)
      %% SET.TI
      
      
      release(obj);
      
      ki = obj.Kp ./ ti;
      ki(isclose(ti, 0)) = 0;
      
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
      
      
      
      ti = obj.Kp ./ obj.Ki;
      ti(isclose(obj.Ki, 0)) = 0;
      
      v = ti;
      
    end
    
    
    function v = get.Td(obj)
      %% GET.TD
      
      
      
      v = obj.Kd ./ obj.Kp;
      
    end
    
  end
  
  
  
  %% CONCRETE IMPLEMENTATION METHODS
  methods ( Access = protected )
    
    function setupImpl(obj, e)
      %% SETUPIMPL
      
      
      ne = numel(e);
      obj.Dimension = ne;
      
      kp = obj.Kp;
      kd = obj.Kd;
      ki = obj.Ki;
      ts = obj.Ts;
      
      obj.A1 =  kp + ki .* ts;
      obj.A2 = -kp;
      
      obj.A1d =         kd ./ ts;
      obj.A2d = -2.0 .* kd ./ ts;
      obj.A3d =         kd ./ ts;
      
      n         = obj.N;
      obj.Tau   = kd ./ ( kp .* n );
      obj.Alpha = ts ./ ( 2 .* obj.Tau );
      obj.Alpha( isnan(obj.Alpha) | isinf(obj.Alpha) ) = 0;
      
    end
    
    
    function resetImpl(obj)
      %% RESETIMPL
      
      
      ne = obj.Dimension;
      
      obj.ErrorBacktrack = zeros(ne, 3);
      if ~isempty(obj.InitialIntegrator)
        obj.OutputBacktrack = obj.InitialIntegrator;
      else
        obj.OutputBacktrack = zeros(ne, 1);
      end
      obj.FD0 = zeros(ne, 1);
      obj.FD1 = zeros(ne, 1);
      obj.D0 = zeros(ne, 1);
      obj.D1 = zeros(ne, 1);
      
    end
    
    
    function v = stepImpl(obj, e)
      %% STEPIMPL
      
      
      alpha = obj.Alpha;
      
      a1 = obj.A1;
      a2 = obj.A2;
      
      a1d = obj.A1d;
      a2d = obj.A2d;
      a3d = obj.A3d;
      
      % Build array of current and previous two backtracked errors
      eb = [ e , obj.ErrorBacktrack(:,[1,2]) ];
      
      obj.D1 = obj.D0;
      obj.D0 = a1d .* eb(:,1) + a2d .* eb(:,2) + a3d .* eb(:,3);
      obj.FD1 = obj.FD0;
      obj.FD0 = ( alpha ./ ( alpha + 1 ) ) .* ( obj.D0 + obj.D1 ) - ( ( alpha - 1 ) ./ ( alpha + 1 ) ) .* obj.FD1;
      
      % Full command
      v = obj.OutputBacktrack + ...
          ... % Part of current error e(tk)
          + a1 .* eb(:,1) + ...
          ... % Part of previous error e(tk - 1)
          + a2 .* eb(:,2) + ...
          ... % Part of derivative of error
          + obj.FD0;
      
      % Store output history
      obj.OutputBacktrack = v;
      % Store error backtracking
      obj.ErrorBacktrack = eb;
      
    end
    
    
    function s = saveObjectImpl(obj)
      %% SAVEOBJECTIMPL
      
      
      
      s = saveObjectImpl@matlab.System(obj);
      
      if isLocked(obj)
        s.Dimension = obj.Dimension;

        s.A1 = obj.A1;
        s.A2 = obj.A2;
        s.A3 = obj.A3;

        s.A1d = obj.A1d;
        s.A2d = obj.A2d;
        s.A3d = obj.A3d;

        s.FD0 = obj.FD0;
        s.FD1 = obj.FD1;

        s.D0 = obj.D0;
        s.D1 = obj.D1;

        s.Tau = obj.Tau;
        s.Alpha = obj.Alpha;
        
      end
      
    end
    
    
    function loadObjectImpl(obj, s, wasInUse)
      %% LOADOBJECTIMPL
      
      
      
      if wasInUse
        obj.Dimension = s.Dimension;

        obj.A1 = s.A1;
        obj.A2 = s.A2;
        obj.A3 = s.A3;

        obj.A1d = s.A1d;
        obj.A2d = s.A2d;
        obj.A3d = s.A3d;

        obj.FD0 = s.FD0;
        obj.FD1 = s.FD1;

        obj.D0 = s.D0;
        obj.D1 = s.D1;

        obj.Tau = s.Tau;
        obj.Alpha = s.Alpha;
        
      end
      
      loadObjectImpl@matlab.System(obj, s, wasInUse);
    end
    
  end
  
end
