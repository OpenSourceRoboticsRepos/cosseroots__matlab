classdef PIDControl_ROS < matlab.System ...
    & smms.system.mixin.ExecTime
  properties
    Kp (:,1) double
    Ki (:,1) double
    Kd (:,1) double
    Ts (:,1) double
    InitialIntegrator (:,1) double
    InitialDerivator (:,1) double
  end
  properties ( Nontunable )
    NumInputs (1,1) double = 1
  end
  properties ( Access = protected )
    Dimension
  end
  properties ( Access = protected ) %( DiscreteState )
    PTerm
    ITerm
    DTerm
    IntegralBacktrack
    ErrorBacktrack
  end
  methods
    function obj = PIDControl_ROS(varargin)
      setProperties(obj, nargin, varargin{:});
    end
  end
  methods ( Access = protected )
    function setupImpl(obj, error, varargin)
      obj.Dimension = numel(error);
      ne = obj.Dimension;
      obj.PTerm = zeros(ne, 1);
      obj.ITerm = zeros(ne, 1);
      obj.DTerm = zeros(ne, 1);
      if isempty(obj.InitialIntegrator)
        obj.InitialIntegrator = zeros(ne, 1);
      else
        if numel(obj.InitialIntegrator) < ne
          obj.InitialIntegrator = repmat(obj.InitialIntegrator, [ne, 1]);
        end
      end
      if isempty(obj.InitialDerivator)
        obj.InitialDerivator = zeros(ne, 1);
      else
        if numel(obj.InitialDerivator) < ne
          obj.InitialDerivator = repmat(obj.InitialDerivator, [ne, 1]);
        end
      end
    end
    function y = stepImpl(obj, error, varargin)
      ts = obj.Ts;
      if nargin < 3 || isempty(varargin{1})
        error_dot = ( error - obj.ErrorBacktrack ) ./ ts;
        obj.ErrorBacktrack = error;
      else
        error_dot = varargin{1};
      end

      p_error_ = error;
      d_error_ = error_dot;

      p_term = obj.Kp * p_error_;

      obj.IntegralBacktrack = obj.IntegralBacktrack + ts * p_error_;
      i_term = obj.Ki * obj.IntegralBacktrack;
      d_term = obj.Kd * d_error_;

      y = p_term + i_term + d_term;

    end
    function resetImpl(obj)
      ne = obj.Dimension;
      obj.PTerm = zeros(ne, 1);
      obj.ITerm = zeros(ne, 1);
      obj.DTerm = zeros(ne, 1);
      obj.IntegralBacktrack = obj.InitialIntegrator ./ obj.Ki;
      obj.ErrorBacktrack    = obj.InitialDerivator ./ obj.Kd .* obj.Ts;
      obj.ErrorBacktrack(isnan(obj.ErrorBacktrack)) = 0;
    end

    function num = getNumInputsImpl(obj)
      num = obj.NumInputs;
    end

    function y1 = getOutputSizeImpl(obj)
      y1 = propagatedInputSize(obj, 1);
    end

    function y1 = getOutputDataTypeImpl(obj)
      y1 = propagatedInputDataType(obj, 1);
    end

    function y1 = isOutputComplexImpl(obj)
      y1 = propagatedInputComplexity(obj, 1);
    end

    function y1 = isOutputFixedSizeImpl(obj)
      y1 = propagatedInputFixedSize(obj, 1);
    end
    
  end
end
