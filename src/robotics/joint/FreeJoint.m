classdef FreeJoint < RigidJoint
  %% FREEJOINT
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = FreeJoint(varargin)
      %% FREEJOINT
      
      
      
      obj@RigidJoint();
      
      obj.HomePosition   = tparzeros();
      obj.PositionLimits = [ -Inf(7, 1) , +Inf(7, 1) ];
      
      obj.PositionNumber = 7;
      obj.VelocityNumber = 6;
      
      setProperties(obj, nargin, varargin{:}, 'Name');
      
    end
    
  end
  
  
  
  %% CONCRETE INTERNAL METHODS
  methods ( Access = protected )
    
    function T = tformImpl(~, q)
      %% TFORMIMPL
      
      
      
      q_ = q(1:7,:);
      
      T = tform(quat2rotm(q_(1:4,:)), trvec(q_(5:7,:)));
      
    end
    
  end
  
  
  
  %% CONCRETE MIXIN METHODS
  methods ( Access = protected )
    
    function setupImpl(obj)
      %% SETUPIMPL
      
      
      
      obj.MotionSubspace   = eye(6, 6);
      obj.VelocitySubspace = zeros(6, 6);
      obj.ForceSubspace    = null(obj.MotionSubspace.', 'r');
      
    end
    
  end
  
end
