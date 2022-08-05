classdef Spherical < robotics.joint.link.Joint
  %% SPHERICAL
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Spherical(varargin)
      %% SPHERICAL
      
      
      
      % Parse arguments
      [args, vargs, nargs] = robotics.joint.link.Joint.parse( ...
          robotics.joint.link.Spherical.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      vargs.Code = 'S';
      vargs.NQ = 4;
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.link.Joint(vargs);
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.link.Spherical';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
