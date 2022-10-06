classdef ( Abstract , Hidden ) FixedAxisJoint < RigidJoint
  %% FIXEDAXISJOINT
  
  
  
  %% INTERNAL PROPERTIES
  properties
    
    JointAxis (3, 1) double
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = FixedAxisJoint(varargin)
      %% FIXEDAXISJOINT
      
      
      
      obj@RigidJoint(varargin{:});
      
    end
    
  end
  
  
  
  %% SETTERS
  methods
    
    function set.JointAxis(obj, v)
      %% SET.JOINTAXIS
      
      
      
      obj.JointAxis = mnormcol(v);
      
      init(obj);
      
    end
    
  end
  
end
