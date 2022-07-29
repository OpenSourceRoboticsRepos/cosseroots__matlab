classdef Fixed < robotics.joint.Joint
  %% FIXED
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Fixed(varargin)
      %% FIXED
      
      
      
      % Parse arguments
      [args, vargs, nargs] = robotics.joint.Joint.parse( ...
          robotics.joint.Fixed.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      vargs.Code = 'X';
      vargs.NQ   = 0;
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.Joint(vargs);
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.Fixed';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
