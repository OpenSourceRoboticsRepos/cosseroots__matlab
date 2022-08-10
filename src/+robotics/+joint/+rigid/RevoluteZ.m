classdef RevoluteZ < robotics.joint.rigid.Revolute
  %% REVOLUTEZ
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = RevoluteZ(varargin)
      %% REVOLUTEZ
      
      
      
      % Parse arguments
      [args, vargs, nargs] = robotics.joint.rigid.RevoluteZ.parse( ...
          robotics.joint.rigid.RevoluteZ.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      vargs.Code = 'Rz';
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.rigid.Revolute(vargs);
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.rigid.RevoluteZ';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
