classdef ( Abstract , Hidden ) Joint < smms.internal.Body
  %% JOINT
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % 
    HomePosition (1, :) double
    
    %
    PositionLimits (2, :) double
    
  end
  
  
  
  %% READ-ONLY PUBLIC PROPERTIES
  properties ( SetAccess = {?smms.internal.Body} )
    
    JointToParent (4, 4) double = eye(4, 4)
    
    ChildToJoint  (4, 4) double = eye(4, 4)
    
    PositionNumber (1, 1) double = 0
    
    VelocityNumber (1, 1) double = 0
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Joint()
      %% JOINT
      
      
      
      obj@smms.internal.Body();
      
    end
    
  end
  
  
  
  %% KINEMATICS MHETODS
  methods ( Sealed )
    
    function [g, eta, etadot] = forward(obj, q, qdot, qddot)
      %% FORWARD
      
      
      
      setup(obj);
      
      [g, eta, etadot] = forwardImpl(obj, q, qdot, qddot);
      
    end
    
    
    function [F0, Qa] = backward(obj, q, qdot, qddot, F1)
      %% BACKWARD
      
      
      
      setup(obj);
      
      [F0, Qa] = backwardImpl(obj, q, qdot, qddot, F1);
      
    end
    
    
    function [vzeta, veta, vetadot] = tangentForward(obj, q, qdot, qddot, vq, vqdot, vqddot)
      %% TANGENTFORWARD
      
      
      
      setup(obj);
      
      [vzeta, veta, vetadot] = tangentForwardImpl(obj, q, qdot, qddot, vq, vqdot, vqddot);
      
    end
    
    
    function [vF0, vQa] = tangentBackward(obj, q, qdot, qddot, F1, vq, vqdot, vqddot, vF1)
      %% TANGENTBACKWARD
      
      
      
      setup(obj);
      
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
      if ~isempty(obj.PositionLimits) && all(~isinf(obj.PositionLimits))
        % Interval boundaries
        a = obj.PositionLimits(1,:);
        b = obj.PositionLimits(2,:);

        % Shift given coordinates to lie in [-1, 1] interval
        q = ( 2 .* q - ( b + a ) ) ./ ( b - a );
        
      end
      
    end
    
    
    function q = configurationnRandn(obj)
      %% CONFIGURATIONRANDN
      
      
      
      setup(obj);
      
      % Normally distributed random numbers
      q = randn([obj.PositionNumber, 1]);
      
      % Adjust for positions limites if all of them are non-finite
      if ~isempty(obj.PositionLimits) && all(~isinf(obj.PositionLimits))
        % Interval boundaries
        a = obj.PositionLimits(1,:);
        b = obj.PositionLimits(2,:);

        % Shift given coordinates to lie in [-1, 1] interval
        q = ( 2 .* q - ( b + a ) ) ./ ( b - a );
        
      end
      
    end
    
  end
  
  
  
  %% ABSTRACT KINEMATICS METHODS
  methods ( Abstract, Access = protected ) 
    
    [g, eta, etadot] = forwardImpl(obj, q, qdot, qddot);
    
    [F0, Qa] = backwardImpl(obj, q, qdot, qddot, F1);
    
    [vzeta, veta, vetadot] = tangentForwardImpl(obj, q, qdot, qddot, vq, vqdot, vqddot);
    
    [vF0, vQa] = tangentBackwardImpl(obj, q, qdot, qddot, F1, vq, vqdot, vqddot, vF1);
    
  end
  
end
