classdef PIDControl_ROS < matlab.System ...
    & smms.system.mixin.ExecTime
  %% PIDCONTROL_ROS
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % Proportional gains
    Kp (:,1) double
    
    % Integral gains
    Ki (:,1) double
    
    % Derivative gains
    Kd (:,1) double
    
    % Sample time of differentiator
    Ts (:,1) double
    
    % Initial value of integrator path
    InitialIntegrator (:,1) double
    
    % Initial value of derivator path
    InitialDerivator (:,1) double
    
  end
  
  
  
  %%
  properties ( Nontunable )
    NumInputs (1,1) double = 1
  end
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Access = protected )
    Dimension
  end
  
  
  
  %% INTERNAL PROPERTIES
  properties ( DiscreteState )
    
    % Last value(s) of integral path
    IntegralBacktrack
    
    % Last value(s) of error / input
    ErrorBacktrack
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = PIDControl_ROS(varargin)
      %% PIDCONTROL_ROS
      
      
      
      setProperties(obj, nargin, varargin{:});
      
    end
    
  end
  
  
  
  %% CONCRETE MIXIN METHODS
  methods ( Access = protected )
    
    function setupImpl(obj, error, varargin)
      %% SETUPIMPL
      
      
      
      % Get dimension of error to initialize internal properties
      obj.Dimension = numel(error);
      ne = obj.Dimension;
      
      % Default value of integrator path if not given
      if isempty(obj.InitialIntegrator)
        obj.InitialIntegrator = zeros(ne, 1);
        
      end
      
      % Ensure initial value of integrator has same dimension as error
      if numel(obj.InitialIntegrator) < ne
        obj.InitialIntegrator = repmat(obj.InitialIntegrator, [ne, 1]);
        
      end
      
      % Default value of derivative path if not given
      if isempty(obj.InitialDerivator)
        obj.InitialDerivator = zeros(ne, 1);
        
      end
      
      % Ensure initial value of integrator has same dimension as error
      if numel(obj.InitialDerivator) < ne
        obj.InitialDerivator = repmat(obj.InitialDerivator, [ne, 1]);
        
      end
      
    end
    
    
    function y = stepImpl(obj, error, varargin)
      %% STEPIMPL
      
      
      
      % Sample time
      ts = obj.Ts;
      
      % If not provided, obtain derivative of error numerically
      if nargin < 3 || isempty(varargin{1})
        error_dot = ( error - obj.ErrorBacktrack ) ./ ts;
      
      % Error derivative provided
      else
        error_dot = varargin{1};
        
      end
      
      % Proportional part
      p_error_ = error;
      % Integral part
      i_error_ = ts .* p_error_ + obj.IntegralBacktrack;
      % Derivative part
      d_error_ = error_dot;
      
      % Store backtracking information
      obj.IntegralBacktrack = i_error_;
      obj.ErrorBacktrack    = p_error_;
      
      % Output
      y = obj.Kp .* p_error_ + ...
          + obj.Ki .* i_error_ + ...
          + obj.Kd .* d_error_;
      
    end
    
    
    function resetImpl(obj)
      %% RESETIMPL
      
      
      
      ne = obj.Dimension;
      
      % Initialize backtracking information
      obj.IntegralBacktrack = obj.InitialIntegrator ./ obj.Ki;
      obj.ErrorBacktrack    = obj.InitialDerivator ./ obj.Kd .* obj.Ts;
      obj.ErrorBacktrack(isnan(obj.ErrorBacktrack)) = 0;
      
    end
    
    
    function num = getNumInputsImpl(obj)
      %% GETNUMINPUTSIMPL
      
      
      
      num = obj.NumInputs;
      
    end
    
    
    function y1 = getOutputSizeImpl(obj)
      %% GETOUTPUTSIZEIMPL
      
      
      y1 = propagatedInputSize(obj, 1);
      
    end
    
    
    function y1 = getOutputDataTypeImpl(obj)
      %% GETOUTPUTDATATYPEIMPL
      
      
      
      y1 = propagatedInputDataType(obj, 1);
      
    end
    
    
    function y1 = isOutputComplexImpl(obj)
      %% ISOUTPUTCOMPLEXIMPL
      
      
      
      y1 = propagatedInputComplexity(obj, 1);
      
    end
    
    
    function y1 = isOutputFixedSizeImpl(obj)
      %% ISOUTPUTFIXEDSIZEIMPL
      
      
      
      y1 = propagatedInputFixedSize(obj, 1);
      
    end
    
  end
  
end
