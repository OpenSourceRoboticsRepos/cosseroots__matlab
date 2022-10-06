classdef ( Abstract , Hidden ) RigidJoint < Joint
  %% RIGIDJOINT
  
  
  
  %% PUBLIC PROPERTIES
  properties
    
    % 
    HomePosition
    
    %
    PositionLimits
    
  end
  
  
  
  %% READ-ONLY PROPERTIES
  properties ( SetAccess = protected )
    
    % 
    ForceSubspace double
    
    % S
    MotionSubspace double
    
    %
    PositionNumber double
    
    %
    VelocityNumber double
    
    % Sdot: time-only derivative of S
    VelocitySubspace double
    
  end
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = RigidJoint(varargin)
      %% RIGIDJOINT
      
      
      
      obj@Joint();
      
    end
    
  end
  
  
  
  %% FINAL PUBLIC METHODS
  methods ( Sealed )
    
    function T = tform(obj, q)
      %% TFORM
      
      
      
      T = tpar2tfom(tpar(obj, q));
      
    end
    
    
    function g = tpar(obj, q)
      %% TPAR
      
      
      
      g = tparImpl(obj, q);
      
    end
    
  end
  
  
  
  %% ABSTRACT INTERNAL METHODS
  methods ( Abstract , Access = protected )
    
    g = tparImpl(obj, q);
    
  end
  
end
