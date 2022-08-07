classdef Spherical < robotics.joint.rigid.RigidJoint
  %% SPHERICAL
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Spherical(varargin)
      %% SPHERICAL
      
      
      
      % Parse arguments
      [args, pargs, nargs] = robotics.joint.rigid.Spherical.parse( ...
          robotics.joint.rigid.Spherical.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      pargs.Code   = 'S';
      pargs.NQ     = 4 + 0;
      pargs.NQdot  = 3 + 0;
      pargs.NQddot = 3 + 0;
      pargs.Q0     = cosseroots.state.joint(tformunit(), twistunit(), twistunit());
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.rigid.RigidJoint(pargs);
      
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
