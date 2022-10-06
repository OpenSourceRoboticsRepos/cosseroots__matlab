classdef FreeJoint < RigidJoint
  %% FREEJOINT
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = FreeJoint(varargin)
      %% FREEJOINT
      
      
      
      obj@RigidJoint(varargin{:});
      
      obj.HomePosition   = tparzeros();
      obj.PositionLimits = [ ...
        -Inf(1, 7) ; ...
        +Inf(1, 7) ; ...
      ];
      
      obj.PositionNumber = 7;
      obj.VelocityNumber = 6;
      
      init(obj);
      
    end
    
  end
  
  
  
  %% CONCRETE INTERNAL METHODS
  methods ( Access = protected )
    
    function g = tparImpl(obj, q)
      %% TPARIMPL
      
      
      
      g = q(1:7,:);
      
    end
    
  end
  
  
  
  %% CONCRETE MIXIN METHODS
  methods ( Access = protected )
    
    function initImpl(obj)
      %% INITIMPL
      
      
      
      obj.MotionSubspace   = eye(6, 6);
      obj.VelocitySubspace = eye(6, 6);
      obj.ForceSubspace    = null(obj.MotionSubspace.', 'r');
      
    end
    
  end
  
end
