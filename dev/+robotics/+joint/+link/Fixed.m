classdef Fixed < robotics.joint.link.Joint
  %% FIXED
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Fixed(varargin)
      %% FIXED
      
      
      
      % Parse arguments
      [args, vargs, nargs] = robotics.joint.link.Joint.parse( ...
          robotics.joint.link.Fixed.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      vargs.Code = 'X';
      vargs.NQ   = 0;
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.link.Joint(vargs);
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.link.Fixed';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
