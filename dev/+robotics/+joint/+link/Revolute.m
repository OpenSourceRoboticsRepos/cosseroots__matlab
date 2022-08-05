classdef Revolute < robotics.joint.link.Joint
  %% REVOLUTE
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = Revolute(varargin)
      %% REVOLUTE
      
      
      
      % Parse arguments
      [args, vargs, nargs] = robotics.joint.link.Joint.parse( ...
          robotics.joint.link.Revolute.inputParser() ...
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
      
      ip.FunctionName    = 'robotics.joint.link.Revolute';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
