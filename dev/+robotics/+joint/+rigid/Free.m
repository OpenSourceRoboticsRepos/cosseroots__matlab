classdef Free < robotics.joint.rigid.RigidJoint
  %% FREE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Free(varargin)
      %% FREE
      
      
      
      % Parse arguments
      [args, pargs, nargs] = robotics.joint.rigid.Free.parse( ...
          robotics.joint.rigid.Free.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      pargs.Code   = 'F';
      pargs.NQ     = 4 + 3;
      pargs.NQdot  = 3 + 3;
      pargs.NQddot = 3 + 3;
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
      
      ip.FunctionName    = 'robotics.joint.rigid.Free';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
