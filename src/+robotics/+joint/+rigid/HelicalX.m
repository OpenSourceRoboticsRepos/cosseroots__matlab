classdef HelicalX < robotics.joint.rigid.Helical
  %% HELICALX
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = HelicalX(varargin)
      %% HELICALX
      
      
      
      % Parse arguments
      [args, pargs, nargs] = robotics.joint.rigid.HelicalX.parse( ...
          robotics.joint.rigid.HelicalX.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      pargs.Code = 'Hx';
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.rigid.Helical(pargs);
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.rigid.HelicalX';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
