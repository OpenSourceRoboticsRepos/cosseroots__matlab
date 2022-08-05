classdef HelicalY < robotics.joint.link.Helical
  %% HELICALY
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = HelicalY(varargin)
      %% HELICALY
      
      
      
      % Parse arguments
      [args, vargs, nargs] = robotics.joint.link.Joint.parse( ...
          robotics.joint.link.HelicalY.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      vargs.Code = 'Hy';
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.link.Helical(vargs);
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.link.HelicalY';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
