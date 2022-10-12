classdef RigidBody < smms.internal.Body
  %% RIGIDBODY
  
  
  
  %% PUBLIC READ-ONLY PROPERTIES
  properties ( SetAccess = {?smms.internal.InternalAccess} )
        
    Joint (1, 1) = missing
    
    SpatialInertiaMatrix (6, 6) double = spatialInertiaMatrix(1, eye(3, 3), zeros(3, 1))
    
  end
  
  
  
  %% PUBLIC DEPENDENT PROPERTIES
  properties ( Dependent )
    
    % Linear mass of body
    Mass (1, 1) double
    
    % 3x3 moment of inertia tensor
    InertiaTensor (3, 3) double
    
    % Position of center of mass wrt point of action
    CenterOfMass  (3, 1) double
    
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
  
  
  
  %% SETTERS
  methods
    
    function set.Mass(obj, v)
      %% SET.MASS
      
      
      
      obj.SpatialInertiaMatrix = spatialInertiaMatrix(v, obj.InertiaTensor, obj.CenterOfMass);
      
    end
    
    
    function set.InertiaTensor(obj, v)
      %% SET.INERTIATENSOR
      
      
      
      obj.SpatialInertiaMatrix = spatialInertiaMatrix(obj.Mass, v, obj.CenterOfMass);
      
    end
    
    
    function set.CenterOfMass(obj, v)
      %% SET.CENTEROFMASS
      
      
      
      obj.SpatialInertiaMatrix = spatialInertiaMatrix(obj.Mass, obj.InertiaTensor, v);
      
    end
    
  end
  
  
  
  %% GETTERS
  methods
    
    function v = get.Mass(obj)
      %% GET.MASS
      
      
      
      v = obj.SpatialInertiaMatrix(6,6);
      
    end
    
    
    function v = get.InertiaTensor(obj)
      %% GET.INERTIATENSOR
      
      
      
      v = obj.SpatialInertiaMatrix(1:3,1:3);
      
    end
    
    
    function v = get.CenterOfMass(obj)
      %% GET.CENTEROFMASS
      
      
      
      v = skew2vec(obj.SpatialInertiaMatrix(1:3,4:6)) ./ obj.Mass;
      
    end
    
  end
  
  
  
  %% CONCRETE PROTECTED MIXIN METHODS
  methods ( Access = {?smms.internal.InternalAccess} )
    
    function setupImpl(obj)
      %% SETUPIMPL
      
      
      
      obj.SpatialInertiaMatrix = rand(6, 6) - rand();
      
    end
    
  end
  
end
