classdef FixedJoint < RigidJoint
  %% FIXEDJOINT
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = FixedJoint(varargin)
      %% FIXEDJOINT
      
      
      
      obj@RigidJoint(varargin{:});
      
      obj.HomePosition   = [];
      obj.PositionLimits = [];
      
      obj.PositionNumber = 0;
      obj.VelocityNumber = 0;
      
      init(obj);
      
    end
    
  end
  
  
  
  %% CONCRETE INTERNAL METHODS
  methods ( Access = protected )
    
    function g = tparImpl(obj, q)
      %% TPARIMPL
      
      
      
      g = tformzeros(size(q, 2));
      
    end
    
  end
  
  
  
  %% CONCRETE MIXIN METHODS
  methods ( Access = protected )
    
    function initImpl(obj)
      %% INITIMPL
      
      
      
      obj.MotionSubspace   = zeros(6, 0);
      obj.VelocitySubspace = zeros(6, 0);
      obj.ForceSubspace    = null(obj.MotionSubspace.', 'r');
      
    end
    
  end
  
end
