classdef HelicalJoint < FixedAxisJoint
  %% HELICALJOINT
  
  
  
  %% JOINT PROPERTIES
  properties ( SetAccess = protected )
    
    Pitch (1, 1) double
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = HelicalJoint(varargin)
      %% HELICALJOINT
      
      
      
      obj@FixedAxisJoint();
      
      obj.JointAxis      = [ 0.0 ; 0.0 ; 1.0 ];
      
      obj.HomePosition   = 0.0;
      obj.PositionLimits = [ ...
        -pi ; ...
        +pi ; ...
      ];
      obj.PositionNumber = 1;
      obj.VelocityNumber = 1;
      obj.Pitch          = 0.1;
      
      obj.JointAxis = ax;
      
      setProperties(obj, nargin, varargin{:}, 'Name', 'JointAxis');
      init(obj);
      
    end
    
  end
  
  
  
  %% CONCRETE INTERNAL METHODS
  methods ( Access = protected )
    
    function g = tparImpl(obj, q)
      %% TPARIMPL
      
      
      
      q_ = q(1,:);
      
      g = tpar( ...
          axang2quat(cat( ...
              1 ...
            , repmat(obj.JointAxis, 1, size(q_, 2)) ...
            , q_ ...
          )) ...
        , trvec(obj.Pitch .* q_ .* obj.JointAxis) ...
      );
      
    end
    
    
    function initImpl(obj)
      %% INITMOTIONSUBSPACE
      
      
      
      obj.MotionSubspace   = cat(1, obj.JointAxis, obj.Pitch * obj.JointAxis);
      obj.VelocitySubspace = zeros(6, 1);
      obj.ForceSubspace    = null(obj.MotionSubspace.', 'r');
      
    end
    
  end
  
end
