classdef RigidJoint < robotics.joint.Joint
  %% RIGIDJOINT
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = RigidJoint(varargin)
      %% RIGIDJOINT
      
      
      
      % Parse arguments
      [args, pargs] = robotics.joint.rigid.RigidJoint.parse( ...
          robotics.joint.rigid.RigidJoint.inputParser() ...
        , varargin{:} ....
      );
      
      % Call parent constructor
      obj@robotics.joint.Joint(pargs);
      
    end
    
  end
  
  
  
  %% PROTECTED STATIC METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.RigidJoint';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
