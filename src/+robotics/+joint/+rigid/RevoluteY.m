classdef RevoluteY < robotics.joint.rigid.Revolute
  %% REVOLUTEY
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = RevoluteY(varargin)
      %% REVOLUTEY
      
      
      
      % Parse arguments
      [args, pargs, nargs] = robotics.joint.rigid.RevoluteY.parse( ...
          robotics.joint.rigid.RevoluteY.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      pargs.Code = 'Ry';
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.rigid.Revolute(pargs);
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.rigid.RevoluteY';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
