classdef RevoluteY < robotics.joint.Revolute
  %% REVOLUTEY
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = RevoluteY(varargin)
      %% REVOLUTEY
      
      
      
      % Parse arguments
      [args, vargs, nargs] = robotics.joint.Joint.parse( ...
          robotics.joint.RevoluteY.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      vargs.Code = 'Ry';
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.Revolute(vargs);
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.RevoluteY';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
