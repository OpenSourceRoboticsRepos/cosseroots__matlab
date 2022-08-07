classdef Prismatic < robotics.joint.rigid.RigidJoint
  %% PRISMATIC
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Prismatic(varargin)
      %% PRISMATIC
      
      
      
      % Parse arguments
      [args, pargs, nargs] = robotics.joint.rigid.Prismatic.parse( ...
          robotics.joint.rigid.Prismatic.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      pargs.NQ = 1;
      pargs.Q0 = cosseroots.state.joint(zeros(1, 1));
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.rigid.RigidJoint(pargs);
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.rigid..Prismatic';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
