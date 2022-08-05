classdef Spherical < robotics.joint.rigid.RigidJoint
  %% SPHERICAL
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Spherical(varargin)
      %% SPHERICAL
      
      
      
      % Parse arguments
      [args, vargs, nargs] = robotics.joint.rigid.Spherical.parse( ...
          robotics.joint.rigid.Spherical.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      vargs.Code = 'S';
      vargs.NQ = 4;
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.rigid.RigidJoint(vargs);
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.rigid.Spherical';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
