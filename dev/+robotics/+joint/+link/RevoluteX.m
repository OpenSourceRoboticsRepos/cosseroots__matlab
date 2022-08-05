classdef RevoluteX < robotics.joint.link.Revolute
  %% REVOLUTEX
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = RevoluteX(varargin)
      %% REVOLUTEX
      
      
      
      % Parse arguments
      [args, vargs, nargs] = robotics.joint.link.Joint.parse( ...
          robotics.joint.link.RevoluteX.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      vargs.Code = 'Rx';
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.link.Revolute(vargs);
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.link.RevoluteX';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
