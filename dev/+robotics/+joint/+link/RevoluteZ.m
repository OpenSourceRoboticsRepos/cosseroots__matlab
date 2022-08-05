classdef RevoluteZ < robotics.joint.link.Revolute
  %% REVOLUTEZ
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = RevoluteZ(varargin)
      %% REVOLUTEZ
      
      
      
      % Parse arguments
      [args, vargs, nargs] = robotics.joint.link.Joint.parse( ...
          robotics.joint.link.RevoluteZ.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      vargs.Code = 'Rz';
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.link.Revolute(vargs);
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.link.RevoluteZ';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
