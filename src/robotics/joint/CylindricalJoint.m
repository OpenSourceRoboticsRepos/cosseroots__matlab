classdef CylindricalJoint < RigidJoint ...
    & FixedAxisJoint
  %% CYLINDRICALJOINT
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = CylindricalJoint(varargin)
      %% CYLINDRICALJOINT
      
      
      
      obj@RigidJoint();
      obj@FixedAxisJoint();
      
      obj.JointAxis      = [ 0.0 ; 0.0 ; 1.0 ];
      
      obj.HomePosition   = 0.0;
      obj.PositionLimits = [ ...
        -pi , -0.5 ; ...
        +pi , +0.5 ; ...
      ];
      obj.PositionNumber = 2;
      obj.VelocityNumber = 2;
      
      init(obj);
      
    end
    
  end
  
  
  
  %% CONCRETE INTERNAL METHODS
  methods ( Access = protected )
    
    function g = tparImpl(obj, q)
      %% TPARIMPL
      
      
      
      g = tpar( ...
          axang2quat(cat( ...
              1 ...
            , repmat(obj.JointAxis, 1, size(q, 2)) ...
            , q(1,:) ...
          )) ...
        , trvec(q(2,:) .* obj.JointAxis) ...
      );
      
    end
    
    
    function initImpl(obj)
      %% INITMOTIONSUBSPACE
      
      
      
      obj.MotionSubspace   = kron(eye(2, 2), obj.JointAxis);
      obj.VelocitySubspace = zeros(6, 2);
      obj.ForceSubspace    = null(obj.MotionSubspace.', 'r');
      
    end
    
  end
  
end
