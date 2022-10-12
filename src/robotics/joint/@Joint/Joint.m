classdef ( Abstract , Hidden ) Joint < smms.internal.Body
  %% JOINT
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % 
    HomePosition (:, 1) double
    
    %
    PositionLimits (:, 2) double
    
  end
  
  
  
  %% READ-ONLY PUBLIC PROPERTIES
  properties ( SetAccess = {?smms.internal.Body} )
    
    PositionNumber (1, 1) double = 0
    
    VelocityNumber (1, 1) double = 0
    
  end
  
  
  
  %% DEPENDENT READ-ONLY PROPERTIES
  properties ( Dependent , SetAccess = {?smms.internal.Body} )
    
    JointToParentTransform (4, 4) double
    
    ChildToJointTransform  (4, 4) double
    
  end
  
  
  
  %% INTERNAL PROPERTIES
  properties ( Hidden, SetAccess = {?smms.internal.Body} )
    
    JointToParentTpar (7, 1) double = tparzeros()
    
    ChildToJointTpar (7, 1) double = tparzeros()
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.JointToParentTransform(obj, v)
      %% SET.JOINTTOPARENTTRANSFORM
      
      
      
      obj.JointToParentTpar = tform2tpar(v);
      
    end
    
    
    function set.ChildToJointTransform(obj, v)
      %% SET.CHILDTOJOINTTRANSFORM
      
      
      
      obj.ChildToJointTpar = tform2tpar(v);
      
    end
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.JointToParentTransform(obj)
      %% GET.JOINTTOPARENTTRANSFORM
      
      
      
      v = tpar2tform(obj.JointToParentTpar);
      
    end
    
    
    function v = get.ChildToJointTransform(obj)
      %% GET.CHILDTOJOINTTRANSFORM
      
      
      
      v = tpar2tform(obj.ChildToJointTpar);
      
    end
    
  end
  
  
  
  %% KINEMATICS MHETODS
  methods ( Sealed )
    
    function [g, eta, etadot] = forward(obj, varargin)
      %% FORWARD
      
      
      
      setup(obj);
      
      [q, qdot, qddot, ~] = validateDynamicsInputs(obj, varargin{:});
      
      [g, eta, etadot] = forwardImpl(obj, q, qdot, qddot);
      
    end
    
    
    function [F0, Qa] = backward(obj, varargin)
      %% BACKWARD
      
      
      
      setup(obj);
      
      [q, qdot, qddot, F1] = validateDynamicsInputs(obj, varargin{:});
      
      [F0, Qa] = backwardImpl(obj, q, qdot, qddot, F1);
      
    end
    
    
    function [vzeta, veta, vetadot] = tangentForward(obj, varargin)
      %% TANGENTFORWARD
      
      
      
      setup(obj);
      
      [q, qdot, qddot, ~, vq, vqdot, vqddot, ~] = validateTangentDynamicsInputs(obj, varargin{:});
      
      [vzeta, veta, vetadot] = tangentForwardImpl(obj, q, qdot, qddot, vq, vqdot, vqddot);
      
    end
    
    
    function [vF0, vQa] = tangentBackward(obj, varargin)
      %% TANGENTBACKWARD
      
      
      
      setup(obj);
      
      [q, qdot, qddot, F1, vq, vqdot, vqddot, vF1] = validateTangentDynamicsInputs(obj, varargin{:});
      
      [vF0, vQa] = tangentBackwardImpl(obj, q, qdot, qddot, F1, vq, vqdot, vqddot, vF1);
      
    end
    
    
    function q = configurationZeros(obj)
      %% CONFIGURATIONZEROS
      
      
      
      setup(obj);
      
      q = zeros(obj.PositionNumber, 1);
      
    end
    
    
    function q = configurationRand(obj)
      %% CONFIGURATIONRAND
      
      
      
      setup(obj);
      
      % Uniformly distributed random numbers
      q = rand([obj.PositionNumber, 1]);
      
      % Adjust for positions limites if all of them are non-finite
      if ~isempty(obj.PositionLimits) && all(all(~isinf(obj.PositionLimits)))
        % Interval boundaries
        a = obj.PositionLimits(:,1);
        b = obj.PositionLimits(:,2);

        % Shift given coordinates to lie in [-1, 1] interval
        q = ( 2 .* q - ( b + a ) ) ./ ( b - a );
        
      end
      
    end
    
    
    function q = configurationRandn(obj)
      %% CONFIGURATIONRANDN
      
      
      
      setup(obj);
      
      % Normally distributed random numbers
      q = randn([obj.PositionNumber, 1]);
      
      % Adjust for positions limites if all of them are non-finite
      if ~isempty(obj.PositionLimits) && all(all(~isinf(obj.PositionLimits)))
        % Interval boundaries
        a = obj.PositionLimits(:,1);
        b = obj.PositionLimits(:,2);

        % Shift given coordinates to lie in [-1, 1] interval
        q = ( 2 .* q - ( b + a ) ) ./ ( b - a );
        
      end
      
    end
    
  end
  
  
  
  %% INTERNAL FINAL METHODS
  methods ( Sealed, Access = protected )
    
    [out1, out2, out3, out4] = validateDynamicsInputs(obj, varargin)
    %% VALIDATEDYNAMICSINPUTS
    % 
    % [Q, QDOT, QDDOT_TAU, F1] = VALIDATEDYNAMICSINPUTS(OBJ)
    % 
    % VALIDATEDYNAMICSINPUTS(OBJ, Q)
    % 
    % VALIDATEDYNAMICSINPUTS(OBJ, Q, QDOT)
    % 
    % VALIDATEDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT_TAU)
    % 
    % VALIDATEDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT_TAU, F1)
    %
    % Inputs:
    %
    %   OBJ                     Description of argument OBJ
    %
    % Outputs:
    %
    %   OUT1                    Description of argument OUT1
    % 
    %   OUT2                    Description of argument OUT2
    % 
    %   OUT3                    Description of argument OUT3
    % 
    %   OUT4                    Description of argument OUT4
    
    
    [out1, out2, out3, out4, out5, out6, out7, out8] = validateTangentDynamicsInputs(obj, varargin)
    %% VALIDATETANGENTDYNAMICSINPUTS
    %
    % [Q, QDOT, QDDOT_TAU, F1, VQ, VQDOT, VQDDOT_VTAU, VF1] = VALIDATETANGENTDYNAMICSINPUTS(OBJ)
    % 
    % VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q)
    % 
    % VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q, QDOT)
    % 
    % VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT_TAU)
    % 
    % VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT_TAU, F1)
    % 
    % VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT_TAU, F1, VQ)
    % 
    % VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT_TAU, F1, VQ, VQDOT)
    % 
    % VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT_TAU, F1, VQ, VQDOT, VQDDOT_TAU)
    % 
    % VALIDATETANGENTDYNAMICSINPUTS(OBJ, Q, QDOT, QDDOT_TAU, F1, VQ, VQDOT, VQDDOT_TAU, VF1)
    %
    % Inputs:
    %
    %   OBJ                     Description of argument OBJ
    %
    % Outputs:
    %
    %   OUT1                    Description of argument OUT1
    % 
    %   OUT2                    Description of argument OUT2
    % 
    %   OUT3                    Description of argument OUT3
    % 
    %   OUT4                    Description of argument OUT4
    % 
    %   OUT5                    Description of argument OUT5
    % 
    %   OUT6                    Description of argument OUT6
    % 
    %   OUT7                    Description of argument OUT7
    % 
    %   OUT8                    Description of argument OUT8
    
  end
  
  
  
  %% ABSTRACT KINEMATICS METHODS
  methods ( Abstract, Access = protected ) 
    
    [g, eta, etadot] = forwardImpl(obj, q, qdot, qddot);
    
    [F0, Qa] = backwardImpl(obj, q, qdot, qddot, F1);
    
    [vzeta, veta, vetadot] = tangentForwardImpl(obj, q, qdot, qddot, vq, vqdot, vqddot);
    
    [vF0, vQa] = tangentBackwardImpl(obj, q, qdot, qddot, F1, vq, vqdot, vqddot, vF1);
    
  end
  
end
