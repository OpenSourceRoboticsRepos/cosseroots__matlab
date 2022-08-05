classdef Free < robotics.joint.link.Joint
  %% FREE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Free(varargin)
      %% FREE
      
      
      
      % Parse arguments
      [args, vargs, nargs] = robotics.joint.link.Joint.parse( ...
          robotics.joint.link.Free.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      vargs.Code = 'F';
      vargs.NQ   = 4 + 3;
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.link.Joint(vargs);
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.link.Free';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
