classdef ( Abstract , Hidden ) RigidJoint < Joint
  %% RIGIDJOINT
  
  
  
  %% PUBLIC DEPENDENT PROPERTIES
  properties ( Dependent )
    
    % Linear mass of body
    Mass (1, 1) double
    
    % 3x3 moment of inertia tensor
    InertiaTensor (3, 3) double
    
    % Position of center of mass wrt point of action
    CenterOfMass  (3, 1) double
    
  end
  
  
  
  %% READ-ONLY PROPERTIES
  properties ( SetAccess = {?smms.internal.InternalAccess} )
    
    % Spatial inertia matrix of joint
    SpatialInertiaMatrix (6, 6) double = spatialInertiaMatrix(0, zeros(3, 3), zeros(3, 1))
    
    % Matrix providing the force-subspace mapping
    ForceSubspace (6, :) double
    
    % Matrix of motion subspace of joint, sometimes referred to as S
    MotionSubspace (6, :) double
    
    % Time-derivative of motion subspace matrix, sometimes referred to as Sdot
    VelocitySubspace (6, :) double
    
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
  
  
  
  %% FINAL KINEMATICS METHODS
  methods ( Sealed , Access = protected )
    
    [g, eta, etadot] = forwardImpl(obj, q, qdot, qddot)
      %% FORWARDIMPL
    
    
    [F0, Qa] = backwardImpl(obj, q, qdot, qddot, F1)
      %% BACKWARDIMPL
    
    
    [vzeta, veta, vetadot] = tangentForwardImpl(obj, q, qdot, qddot, vq, vqdot, vqddot)
      %% TANGENTFORWARDIMPL
    
    
    [vF0, vQa] = tangentBackwardImpl(obj, q, qdot, qddot, F1, vq, vqdot, vqddot, vF1)
      %% TANGENTBACKWARDIMPL
      
      
  end
  
  
  
  %% ABSTRACT INTERNAL METHODS
  methods ( Abstract , Access = protected )
    
    g = tparImpl(obj, q);
    
  end
  
end
