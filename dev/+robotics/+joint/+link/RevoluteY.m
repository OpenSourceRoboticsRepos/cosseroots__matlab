classdef RevoluteY < robotics.joint.link.Revolute
  %% REVOLUTEY
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = RevoluteY(varargin)
      %% REVOLUTEY
      
      
      
      % Parse arguments
      [args, vargs, nargs] = robotics.joint.link.Joint.parse( ...
          robotics.joint.link.RevoluteY.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      vargs.Code = 'Ry';
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.link.Revolute(vargs);
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.link.RevoluteY';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
