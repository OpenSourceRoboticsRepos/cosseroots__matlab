classdef SphericalJoint < RigidJoint
  %% SPHERICALJOINT
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = SphericalJoint(varargin)
      %% SPHERICALJOINT
      
      
      
      obj@RigidJoint();
      
      obj.HomePosition   = quatzeros();
      obj.PositionLimits = [ ...
        -Inf(1, 4) ; ...
        +Inf(1, 4) ; ...
      ];
      obj.PositionNumber = 4;
      obj.VelocityNumber = 3;
      
      setProperties(obj, nargin, varargin{:}, 'Name');
      init(obj);
      
    end
    
  end
  
  
  
  %% CONCRETE INTERNAL METHODS
  methods ( Access = protected )
    
    function g = tparImpl(~, q)
      %% TPARIMPL
      
      
      
      g = quat2tpar(q(1:4,:));
    
    end
    
    
    function initImpl(obj)
      %% INITMOTIONSUBSPACE
      
      
      
      obj.MotionSubspace   = cat(1, eye(3, 3), zeros(3, 3));
      obj.VelocitySubspace = zeros(6, 3);
      obj.ForceSubspace    = null(obj.MotionSubspace.', 'r');
      
    end
    
  end
  
end
