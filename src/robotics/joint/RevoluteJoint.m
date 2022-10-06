classdef RevoluteJoint < FixedAxisJoint
  %% REVOLUTEJOINT
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = RevoluteJoint(varargin)
      %% REVOLUTEJOINT
      
      
      
      obj@FixedAxisJoint();
      
      obj.JointAxis      = [ 0.0 ; 0.0 ; 1.0 ];
      
      obj.HomePosition   = 0.0;
      obj.PositionLimits = [ ...
        -pi ; ...
        +pi ; ...
      ];
      obj.PositionNumber = 1;
      obj.VelocityNumber = 1;
      
      obj.JointAxis = ax;
      
      setProperties(obj, nargin, varargin{:}, 'Name', 'JointAxis');
      init(obj);
      
    end
    
  end
  
  
  
  %% CONCRETE INTERNAL METHODS
  methods ( Access = protected )
    
    function g = tparImpl(obj, q)
      %% TPARIMPL
      
      
      
      g = axang2tpar(cat( ...
          1 ...
        , repmat(obj.JointAxis, [1, size(q, 2)]) ...
        , q(1,:) ...
      ));
    
    end
    
    
    function initImpl(obj)
      %% INITMOTIONSUBSPACE
      
      
      
      obj.MotionSubspace   = cat(1, obj.JointAxis, zeros(3, 1));
      obj.VelocitySubspace = zeros(6, 1);
      obj.ForceSubspace    = null(obj.MotionSubspace.', 'r');
      
    end
    
  end
  
end
