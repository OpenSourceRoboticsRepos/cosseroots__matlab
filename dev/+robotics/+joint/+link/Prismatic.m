classdef Prismatic < robotics.joint.link.Joint
  %% PRISMATIC
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Prismatic(varargin)
      %% PRISMATIC
      
      
      
      % Parse arguments
      [args, vargs, nargs] = robotics.joint.link.Joint.parse( ...
          robotics.joint.link.Prismatic.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      vargs.NQ = 1;
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.link.Joint(vargs);
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.link.Prismatic';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
