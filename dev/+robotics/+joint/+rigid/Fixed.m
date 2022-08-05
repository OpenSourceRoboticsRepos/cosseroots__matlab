classdef Fixed < robotics.joint.rigid.RigidJoint
  %% FIXED
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Fixed(varargin)
      %% FIXED
      
      
      
      % Parse arguments
      [args, vargs, nargs] = robotics.joint.rigid.Fixed.parse( ...
          robotics.joint.rigid.Fixed.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      vargs.Code = 'X';
      vargs.NQ   = 0;
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.rigid.RigidJoint(vargs);
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.rigid.Fixed';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
