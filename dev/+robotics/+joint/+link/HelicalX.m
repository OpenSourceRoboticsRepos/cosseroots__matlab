classdef HelicalX < robotics.joint.link.Helical
  %% HELICALX
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = HelicalX(varargin)
      %% HELICALX
      
      
      
      % Parse arguments
      [args, vargs, nargs] = robotics.joint.link.Joint.parse( ...
          robotics.joint.link.HelicalX.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      vargs.Code = 'Hx';
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.link.Helical(vargs);
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.link.HelicalX';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
