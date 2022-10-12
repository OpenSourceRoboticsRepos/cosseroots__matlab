classdef ( Abstract , Hidden ) RigidJoint < Joint
  %% RIGIDJOINT
  
  
  
  %% PUBLIC READ-ONLY PROPERTIES
  properties ( SetAccess = {?smms.internal.InternalAccess} )
     
    SpatialInertiaMatrix (6, 6) double = spatialInertiaMatrix(0, zeros(3, 3), zeros(3, 1))
    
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
  
  
  
  %% READ-ONLY PROPERTIES
  properties ( SetAccess = {?smms.internal.InternalAccess} )
    
    % Matrix providing the force-subspace mapping
    ForceSubspace (6, :) double
    
    % Matrix of motion subspace of joint, sometimes referred to as S
    MotionSubspace (6, :) double
    
    % Time-derivative of motion subspace matrix, sometimes referred to as Sdot
    VelocitySubspace (6, :) double
    
  end
  
  
  
  %% FINAL PUBLIC METHODS
  methods ( Sealed )
    
    function T = tform(obj, q)
      %% TFORM Calculate the joint's local transformation matrix
      %
      % T = TFORM(JOINT, Q) calculates the local joint transformation matrices
      % from parent/preceeding side to child/suceeding side. It does not take
      % into account any offsets on either the parent or child side.
      %
      % Inputs:
      %
      %   Q                 PxN array of joint position values.        
      %
      % Outputs:
      %
      %   T                 4x4xN array of transformations
      
      
      
      T = tpar2tform(tpar(obj, q));
      
    end
    
    
    function g = tpar(obj, q)
      %% TPAR Calculate the joint's local transformation parameters
      %
      % G = TPAR(JOINT, Q) calculates the local joint transformation parameters
      % from parent/preceeding side to child/suceeding side. It does not take
      % into account any offsets on either the parent or child side.
      %
      % Inputs:
      %
      %   Q                 PxN array of joint position values.        
      %
      % Outputs:
      %
      %   G                 7xN array of transformations
      
      
      
      g = tparmul( ...
            obj.JointToParentTpar ...
          , tparmul( ...
              tparImpl(obj, q) ...
            , obj.ChildToJointTpar ...
          ) ...
        );
      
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
