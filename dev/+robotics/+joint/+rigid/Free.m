classdef Free < robotics.joint.rigid.RigidJoint
  %% FREE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Free(varargin)
      %% FREE
      
      
      
      % Parse arguments
      [args, vargs, nargs] = robotics.joint.rigid.Free.parse( ...
          robotics.joint.rigid.Free.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      vargs.Code = 'F';
      vargs.NQ   = 4 + 3;
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.rigid.RigidJoint(vargs);
      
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
