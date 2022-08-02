classdef HelicalZ < robotics.joint.Helical
  %% HELICALZ
  
  
  
  %% CONSTRUCTOR METHODS
  methods
    
    function obj = HelicalZ(varargin)
      %% HELICALZ
      
      
      
      % Parse arguments
      [args, vargs, nargs] = robotics.joint.Joint.parse( ...
          robotics.joint.HelicalZ.inputParser() ...
        , varargin{:} ...
      );
      
      % Set properties for parent
      vargs.Code = 'Hz';
      
      % Call parent constructor with left-over arguments
      obj@robotics.joint.Helical(vargs);
      
    end
    
  end
  
  
  
  %% STATIC PRIVATE METHODS
  methods ( Static, Access = private )
    
    function ip = inputParser()
      %% INPUTPARSER
      
      
      
      ip = inputParser();
      
      ip.FunctionName    = 'robotics.joint.HelicalZ';
      ip.CaseSensitive   = false;
      ip.KeepUnmatched   = true;
      ip.PartialMatching = true;
      ip.StructExpand    = true;
      
    end
    
  end
  
end
