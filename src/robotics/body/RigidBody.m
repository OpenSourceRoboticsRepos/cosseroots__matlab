classdef RigidBody < Body
  %% RIGIDBODY
  
  
  
  %% PUBLIC READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    SpatialInertiaMatrix
    
    Joint
    
    Visual
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = RigidBody(name, varargin)
      %% RIGIDBODY
      
      
      
      narginchk(1, Inf);
      
      nargoutchk(0, 1);
      
      obj@Body(name);
      
    end
    
  end
  
end
