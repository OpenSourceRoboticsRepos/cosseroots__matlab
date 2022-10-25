classdef SphericalJoint < RigidJoint
  %% SPHERICALJOINT
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = SphericalJoint(varargin)
      %% SPHERICALJOINT
      
      
      
      obj@RigidJoint();
      
      obj.HomePosition   = quatzeros();
      obj.PositionLimits = [ -Inf(4, 1) , +Inf(4, 1) ];
      obj.PositionNumber = 4;
      obj.VelocityNumber = 3;
      
      setProperties(obj, nargin, varargin{:}, 'Name');
      
    end
    
  end
  
  
  
  %% CONFIGURATION METHODS
  methods
    
    function q = configurationRand(~)
      %% CONFIGURATIONRAND
      
      
      
      q = quatrand();
      
    end
    
    
    function q = configurationRandn(~)
      %% CONFIGURATIONRANDN
      
      
      
      q = quatrandn();
      
    end
    
  end
  
  
  
  %% CONCRETE INTERNAL METHODS
  methods ( Access = protected )
    
    function T = tformImpl(~, q)
      %% TFORMIMPL
      
      
      
      q_ = q(1:4,:);
      
      T = quat2tform(q_);
    
    end
    
    
    function setupImpl(obj)
      %% SETUPIMPL
      
      
      
      obj.MotionSubspace   = cat(1, eye(3, 3), zeros(3, 3));
      obj.VelocitySubspace = zeros(6, 3);
      obj.ForceSubspace    = null(obj.MotionSubspace.', 'r');
      
    end
    
  end
  
end
