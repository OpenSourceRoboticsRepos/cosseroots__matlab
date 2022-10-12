classdef ( Abstract , Hidden ) RigidJoint < Joint ...
    & RigidBody
  %% RIGIDJOINT
  
  
  
  %% READ-ONLY PROPERTIES
  properties ( SetAccess = {?smms.internal.InternalAccess} )
    
    % 
    ForceSubspace double
    
    % S
    MotionSubspace double
    
    % Sdot: time-only derivative of S
    VelocitySubspace double
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = RigidJoint()
      %% RIGIDJOINT
      
      
      
      obj@Joint();
      obj@RigidBody();
      
    end
    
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
