classdef Cylindrical < robotics.joint.rigid.RigidJoint
  %% CYLINDRICAL
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Cylindrical(varargin)
      %% CYLINDRICAL
      
      
      
      % Parse arguments
      [args, pargs, nargs] = robotics.joint.rigid.Cylindrical.parse( ...
          robotics.joint.rigid.Cylindrical.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      pargs.NQ = 2;
      pargs.Q0 = cosseroots.state.joint(zeros(2, 1));
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.rigid.RigidJoint(pargs);
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.rigid.Cylindrical';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
