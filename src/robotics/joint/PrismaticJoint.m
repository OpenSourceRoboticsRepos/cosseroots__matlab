classdef PrismaticJoint < RigidJoint ...
    & FixedAxisJoint
  %% PRISMATICJOINT
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = PrismaticJoint(ax, varargin)
      %% PRISMATICJOINT
      
      
      
      obj@RigidJoint();
      obj@FixedAxisJoint();
      
      obj.JointAxis      = [ 0.0 ; 0.0 ; 1.0 ];
      
      obj.HomePosition   = 0.0;
      obj.PositionLimits = [ ...
        -0.5 ; ...
        +0.5 ; ...
      ];
      obj.PositionNumber = 1;
      obj.VelocityNumber = 1;
      
      obj.JointAxis = ax;
      
      init(obj);
      
    end
    
  end
  
  
  
  %% CONCRETE INTERNAL METHODS
  methods ( Access = protected )
    
    
    function g = tparImpl(obj, q)
      %% TPARIMPL
      
      
      
      g = trvec2tpar(obj.JointAxis .* q(1,:));
      
    end
    
    
    function initImpl(obj)
      %% INITMOTIONSUBSPACE
      
      
      
      obj.MotionSubspace   = cat(1, zeros(3, 1), obj.JointAxis);
      obj.VelocitySubspace = zeros(6, 1);
      obj.ForceSubspace    = null(obj.MotionSubspace.', 'r');
      
    end
    
  end
  
end
