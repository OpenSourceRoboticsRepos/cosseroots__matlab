classdef RevoluteX < robotics.joint.rigid.Revolute
  %% REVOLUTEX
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = RevoluteX(varargin)
      %% REVOLUTEX
      
      
      
      % Parse arguments
      [args, pargs, nargs] = robotics.joint.rigid.RevoluteX.parse( ...
          robotics.joint.rigid.RevoluteX.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      pargs.Code = 'Rx';
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.rigid.Revolute(pargs);
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.rigid.RevoluteX';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
