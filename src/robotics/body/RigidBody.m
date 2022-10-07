classdef RigidBody < smms.internal.Body
  %% RIGIDBODY
  
  
  
  %% PUBLIC READ-ONLY PROPERTIES
  properties ( SetAccess = {?smms.internal.InternalAccess} )
    
    SpatialInertiaMatrix
    
    Joint
    
    Visual
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = RigidBody(varargin)
      %% RIGIDBODY
      
      
      
      narginchk(1, Inf);
      
      nargoutchk(0, 1);
      
      obj@smms.internal.Body();
      
      setProperties(obj, nargin, varargin{:}, 'Name');
      
    end
    
  end
  
  
  
  %% CONCRETE PROTECTED MIXIN METHODS
  methods ( Access = {?smms.internal.InternalAccess} )
    
    function initImpl(obj)
      %% INITIMPL
      
      
      
      obj.SpatialInertiaMatrix = rand(6, 6) - rand();
      
    end
    
  end
  
end
